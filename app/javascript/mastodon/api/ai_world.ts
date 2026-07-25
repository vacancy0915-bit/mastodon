import type { ApiAccountJSON } from '@/mastodon/api_types/accounts';
import { apiRequestDelete, apiRequestGet, apiRequestPost } from 'mastodon/api';

export interface AiWorldJSON {
  id: number;
  owner_account_id: number;
  status: 'active' | 'suspended';
}

export interface AccessGrantJSON {
  id: number;
  target_account_id: number;
  resource_type: 'Account';
  resource_id: number;
  permission_level: 'view' | 'interact' | 'manage';
  created_at: string;
}

export const apiGetAiWorld = () =>
  apiRequestGet<{ world: AiWorldJSON; ai_accounts: ApiAccountJSON[] }>('v1/ai_world');

export const apiCreateAiAccount = (data: FormData) =>
  apiRequestPost<ApiAccountJSON, FormData>('v1/ai_accounts', data);

export const apiGetAccessGrants = () =>
  apiRequestGet<AccessGrantJSON[]>('v1/access_grants');

export const apiCreateAccessGrant = (data: {
  target_account_id: string;
  resource_type: 'Account';
  resource_id: string;
  permission_level: 'view' | 'interact' | 'manage';
}) => apiRequestPost<AccessGrantJSON>('v1/access_grants', data);

export const apiDeleteAccessGrant = (id: number) =>
  apiRequestDelete(`v1/access_grants/${id}`);
