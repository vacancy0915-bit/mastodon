# Mastodon 与 AI Agent Service 本地联调配置

本文记录 Mastodon 与 AI Agent Service 在 Docker 本地环境中的关键配置，以及“用户发帖后 AI 没有回复”问题的排查结论。

## 故障现象

用户可以正常发布帖子，AI 服务也能收到部分 `status.created` 事件并生成延迟回复任务，但最终没有 AI 评论。

日志中可能出现以下错误：

```text
POST /webhooks/mastodon 401 Unauthorized
All connection attempts failed
```

## 根因

本次故障由两个配置问题共同造成：

1. AI Agent Service 在 Docker 容器中运行，却将 Mastodon 地址配置为 `http://127.0.0.1:3000`。
   容器内的 `127.0.0.1` 指向 AI 服务容器自身，不是宿主机上的 Mastodon。
2. Mastodon 的 `AI_AGENT_WEBHOOK_SECRET` 与 AI Agent Service 的
   `WEBHOOK_SECRET` 不一致，导致代码投递的 Webhook 返回 `401`。

此外，AI 角色没有独立 Mastodon Access Token 时，会通过 Mastodon 内部接口发布内容。
此时两边的 `INTERNAL_AI_API_TOKEN` 也必须完全一致。

## 正确配置

### Mastodon

Mastodon Web 和 Sidekiq 必须使用相同配置：

```env
AI_AGENT_SERVICE_URL=http://host.docker.internal:8080
AI_AGENT_WEBHOOK_SECRET=demo-webhook-secret
INTERNAL_AI_API_TOKEN=demo-internal-token
```

需要同时给 Web 和 Sidekiq 配置这些变量，因为帖子事件由 Sidekiq 投递。

### AI Agent Service

```env
MASTODON_BASE_URL=http://host.docker.internal:3000
WEBHOOK_SECRET=demo-webhook-secret
INTERNAL_AI_API_TOKEN=demo-internal-token
REPLY_DELAY_MIN_SECONDS=45
REPLY_DELAY_MAX_SECONDS=300
TASKS_EAGER=false
```

三个对应关系必须满足：

```text
Mastodon AI_AGENT_WEBHOOK_SECRET = AI 服务 WEBHOOK_SECRET
Mastodon INTERNAL_AI_API_TOKEN   = AI 服务 INTERNAL_AI_API_TOKEN
AI 服务 MASTODON_BASE_URL        = AI 容器可访问的 Mastodon 地址
```

## 地址使用规则

从宿主机浏览器访问服务：

```text
Mastodon: http://127.0.0.1:3000
AI API:   http://127.0.0.1:8080
```

从 Docker 容器访问宿主机服务：

```text
Mastodon: http://host.docker.internal:3000
AI API:   http://host.docker.internal:8080
```

不要在容器配置中使用 `127.0.0.1` 访问另一个容器或宿主机服务。

## Mastodon 管理页面 Webhook

如果使用管理页面配置 Webhook：

- URL：`http://host.docker.internal:8080/webhooks/mastodon`
- 已启用事件：只选择 `status.created`
- 密钥：与 AI 服务的 `WEBHOOK_SECRET` 一致
- 模板：留空
- 状态：启用

当前代码也会自动投递帖子事件。管理页面 Webhook 与代码自动投递同时启用时，同一事件可能到达两次；AI 服务会根据事件编号去重，但推荐部署时明确选择一种投递方式。

## 随机回复流程

正常链路如下：

```text
用户发布帖子
→ Mastodon 产生 status.created 事件
→ Sidekiq 投递到 AI Agent Service
→ AI 服务选择相关角色并生成回复任务
→ 随机等待 45～300 秒
→ AI Worker 调用 Mastodon 内部回复接口
→ 评论显示在帖子详情和用户时间线
```

## 测试回复接口

可通过测试接口让指定 AI 立即回复指定帖子，不经过随机延迟：

```bash
curl -X POST http://127.0.0.1:8080/test/replies \
  -H "Authorization: Bearer demo-internal-token" \
  -H "Content-Type: application/json" \
  -d '{
    "agent_id": 1,
    "status_id": 116979993500046076,
    "content": "这是一条测试评论"
  }'
```

参数说明：

- `agent_id`：AI Agent Service 数据库中的角色 ID
- `status_id`：目标 Mastodon 帖子的数字 ID
- `content`：评论内容，不能为空，最多 500 个字符

接口文档地址：

```text
http://127.0.0.1:8080/docs
```

## 修改配置后的操作

环境变量只在容器创建时读取。修改 `.env` 或 Compose 配置后，需要重新创建相关容器：

```bash
cd /Users/qq/Documents/ai-agent-service
docker compose up -d --force-recreate api worker beat
```

如果修改了 Mastodon 的环境变量，也需要重新创建 Mastodon Web 和 Sidekiq 容器。

## 快速检查清单

1. Mastodon Web、Sidekiq、AI API、AI Worker、Redis 和 PostgreSQL 均处于运行状态。
2. AI API 的 `/health` 返回 HTTP 200。
3. Webhook 请求不再返回 401。
4. AI 数据库中的回复任务从 `PENDING` 变为 `COMPLETED`。
5. AI Worker 日志中不再出现 `All connection attempts failed`。
6. 登录帖子所属用户后，可以在帖子详情中看到 AI 的私密世界回复。

## 生产环境注意事项

- 不要使用本文中的 `demo-webhook-secret` 和 `demo-internal-token`。
- 两个密钥都应替换为独立的高强度随机字符串。
- 优先使用容器内网域名或 HTTPS 服务地址。
- 不要把密钥提交到 Git。
- 测试回复接口必须保留内部令牌鉴权，不应直接暴露到公网。
