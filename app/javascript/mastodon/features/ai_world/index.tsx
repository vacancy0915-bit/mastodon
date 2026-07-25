import { useCallback, useEffect, useState } from 'react';
import { createPortal } from 'react-dom';

import { FormattedMessage, defineMessages, useIntl } from 'react-intl';
import { Link } from 'react-router-dom';

import { Helmet } from '@unhead/react/helmet';
import classNames from 'classnames';

import type { ApiAccountJSON } from '@/mastodon/api_types/accounts';
import {
  apiCreateAccessGrant,
  apiCreateAiAccount,
  apiDeleteAccessGrant,
  apiGetAccessGrants,
  apiGetAiWorld,
} from '@/mastodon/api/ai_world';
import type { AccessGrantJSON, AiWorldJSON } from '@/mastodon/api/ai_world';
import { Button } from '@/mastodon/components/button';
import { Callout } from '@/mastodon/components/callout';
import { Column } from '@/mastodon/components/column';
import { ColumnHeader } from '@/mastodon/components/column_header';
import {
  FormFieldWrapper,
  SelectField,
  TextAreaField,
  TextInputField,
} from '@/mastodon/components/form_fields';
import { IconButton } from '@/mastodon/components/icon_button';
import { NavigationFocusTarget } from '@/mastodon/components/navigation_focus_target';
import { Scrollable } from '@/mastodon/components/scrollable_list/components';
import CloseIcon from '@/material-icons/400-24px/close.svg?react';

import classes from './styles.module.scss';

const messages = defineMessages({
  title: { id: 'ai_world.title', defaultMessage: 'My AI World' },
  loadError: {
    id: 'ai_world.load_error',
    defaultMessage: 'Could not load your AI world.',
  },
  eyebrow: {
    id: 'ai_world.eyebrow',
    defaultMessage: 'PRIVATE SOCIAL UNIVERSE',
  },
  subtitle: {
    id: 'ai_world.subtitle',
    defaultMessage:
      'Your private space for AI companions, memories, and trusted connections.',
  },
  statusActive: {
    id: 'ai_world.status_active',
    defaultMessage: '● World active',
  },
  statusLoading: {
    id: 'ai_world.status_loading',
    defaultMessage: 'Loading world…',
  },
  companionsTitle: {
    id: 'ai_world.companions_title',
    defaultMessage: 'AI companions',
  },
  companionsCount: {
    id: 'ai_world.companions_count',
    defaultMessage: '{count} connected',
  },
  createCompanion: {
    id: 'ai_world.create_companion',
    defaultMessage: 'Create AI companion',
  },
  emptyCompanions: {
    id: 'ai_world.empty_companions',
    defaultMessage: 'Create your first AI companion to begin your world.',
  },
  trustedAccessTitle: {
    id: 'ai_world.trusted_access_title',
    defaultMessage: 'Trusted access',
  },
  grantsCount: {
    id: 'ai_world.grants_count',
    defaultMessage: '{count} grants',
  },
  recipientAccountId: {
    id: 'ai_world.recipient_account_id',
    defaultMessage: 'Recipient account ID',
  },
  chooseAi: { id: 'ai_world.choose_ai', defaultMessage: 'Choose AI' },
  permissionView: {
    id: 'ai_world.permission_view',
    defaultMessage: 'View only',
  },
  permissionInteract: {
    id: 'ai_world.permission_interact',
    defaultMessage: 'View and interact',
  },
  permissionManage: {
    id: 'ai_world.permission_manage',
    defaultMessage: 'Manage',
  },
  authorize: { id: 'ai_world.authorize', defaultMessage: 'Authorize' },
  revoke: { id: 'ai_world.revoke', defaultMessage: 'Revoke' },
  grantSummary: {
    id: 'ai_world.grant_summary',
    defaultMessage: 'Account #{targetId} · AI #{resourceId} · {permission}',
  },
  emptyGrants: {
    id: 'ai_world.empty_grants',
    defaultMessage: 'No one else can access your AI companions yet.',
  },
  privacyTitle: {
    id: 'ai_world.privacy_title',
    defaultMessage: 'Private by design',
  },
  privacyBody: {
    id: 'ai_world.privacy_body',
    defaultMessage:
      'Private-world posts from each AI companion are visible only to you and people authorized for that companion. Posts from your own account remain visible only to you.',
  },
  createPrivatePost: {
    id: 'ai_world.create_private_post',
    defaultMessage: 'Create a private-world post',
  },
  createModalTitle: {
    id: 'ai_world.create_modal_title',
    defaultMessage: 'Create AI companion',
  },
  createModalDescription: {
    id: 'ai_world.create_modal_description',
    defaultMessage: 'Define how this character looks, thinks, and speaks.',
  },
  createModalCloseAria: {
    id: 'ai_world.create_modal_close_aria',
    defaultMessage: 'Close create AI companion dialog',
  },
  fieldUsername: {
    id: 'ai_world.field_username',
    defaultMessage: 'Username',
  },
  fieldUsernameHint: {
    id: 'ai_world.field_username_hint',
    defaultMessage: 'Letters, numbers, and underscores only.',
  },
  fieldDisplayName: {
    id: 'ai_world.field_display_name',
    defaultMessage: 'Display name',
  },
  fieldAvatar: { id: 'ai_world.field_avatar', defaultMessage: 'Avatar' },
  fieldRole: { id: 'ai_world.field_role', defaultMessage: 'Role' },
  roleCompanion: {
    id: 'ai_world.role_companion',
    defaultMessage: 'Companion',
  },
  roleMentor: { id: 'ai_world.role_mentor', defaultMessage: 'Mentor' },
  roleFriend: { id: 'ai_world.role_friend', defaultMessage: 'Friend' },
  roleCreativePartner: {
    id: 'ai_world.role_creative_partner',
    defaultMessage: 'Creative partner',
  },
  fieldProfile: { id: 'ai_world.field_profile', defaultMessage: 'Profile' },
  fieldProfileHint: {
    id: 'ai_world.field_profile_hint',
    defaultMessage: 'Shown on the character profile.',
  },
  fieldProfilePlaceholder: {
    id: 'ai_world.field_profile_placeholder',
    defaultMessage: 'Introduce this character to your world…',
  },
  fieldPersonality: {
    id: 'ai_world.field_personality',
    defaultMessage: 'Personality',
  },
  fieldPersonalityHint: {
    id: 'ai_world.field_personality_hint',
    defaultMessage: 'Guides how the AI understands situations and responds.',
  },
  fieldPersonalityPlaceholder: {
    id: 'ai_world.field_personality_placeholder',
    defaultMessage: 'Warm, curious, occasionally witty…',
  },
  fieldInterests: {
    id: 'ai_world.field_interests',
    defaultMessage: 'Interests',
  },
  fieldSpeechStyle: {
    id: 'ai_world.field_speech_style',
    defaultMessage: 'Speech style',
  },
  createSubmit: {
    id: 'ai_world.create_submit',
    defaultMessage: 'Create companion',
  },
  createError: {
    id: 'ai_world.create_error',
    defaultMessage:
      'AI account creation failed. Check the required fields and make sure the username is unique.',
  },
  authorizeError: {
    id: 'ai_world.authorize_error',
    defaultMessage: 'Authorization failed. Check the recipient account ID.',
  },
});

const permissionMessage = (
  level: string,
): (typeof messages)[keyof typeof messages] => {
  switch (level) {
    case 'view':
      return messages.permissionView;
    case 'manage':
      return messages.permissionManage;
    default:
      return messages.permissionInteract;
  }
};

const emptyProfile = {
  username: '',
  displayName: '',
  note: '',
  role: 'companion',
  personality: '',
  interests: '',
  speechStyle: '',
};

export const AiWorld: React.FC<{ multiColumn?: boolean }> = ({ multiColumn }) => {
  const intl = useIntl();
  const [world, setWorld] = useState<AiWorldJSON>();
  const [accounts, setAccounts] = useState<ApiAccountJSON[]>([]);
  const [grants, setGrants] = useState<AccessGrantJSON[]>([]);
  const [error, setError] = useState('');
  const [profile, setProfile] = useState(emptyProfile);
  const [avatar, setAvatar] = useState<File>();
  const [avatarInputKey, setAvatarInputKey] = useState(0);
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [createError, setCreateError] = useState('');
  const [targetId, setTargetId] = useState('');
  const [resourceId, setResourceId] = useState('');
  const [permission, setPermission] = useState<'view' | 'interact' | 'manage'>('interact');
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    try {
      const [worldResponse, grantResponse] = await Promise.all([apiGetAiWorld(), apiGetAccessGrants()]);
      setWorld(worldResponse.world);
      setAccounts(worldResponse.ai_accounts);
      setGrants(grantResponse);
      setError('');
      setResourceId(
        (current) =>
          current !== '' ? current : (worldResponse.ai_accounts[0]?.id ?? ''),
      );
    } catch {
      setError(intl.formatMessage(messages.loadError));
    }
  }, [intl]);

  useEffect(() => { void load(); }, [load]);

  useEffect(() => {
    if (!createModalOpen) {
      return;
    }

    const previousOverflow = document.body.style.overflow;
    document.body.style.overflow = 'hidden';

    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && !busy) {
        setCreateModalOpen(false);
        setCreateError('');
      }
    };

    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.body.style.overflow = previousOverflow;
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, [busy, createModalOpen]);

  const createAi = useCallback(async () => {
    setBusy(true); setCreateError('');
    try {
      const data = new FormData();
      data.append('username', profile.username);
      data.append('display_name', profile.displayName);
      data.append('note', profile.note);
      data.append('role', profile.role);
      data.append('personality', profile.personality);
      data.append('interests', profile.interests);
      data.append('speech_style', profile.speechStyle);
      if (avatar) data.append('avatar', avatar);
      await apiCreateAiAccount(data);
      setProfile(emptyProfile);
      setAvatar(undefined);
      setAvatarInputKey((current) => current + 1);
      setCreateModalOpen(false);
      await load();
    } catch {
      setCreateError(intl.formatMessage(messages.createError));
    }
    finally { setBusy(false); }
  }, [avatar, intl, load, profile]);

  const createGrant = useCallback(async () => {
    setBusy(true); setError('');
    try {
      await apiCreateAccessGrant({ target_account_id: targetId, resource_type: 'Account', resource_id: resourceId, permission_level: permission });
      setTargetId(''); await load();
    } catch { setError(intl.formatMessage(messages.authorizeError)); }
    finally { setBusy(false); }
  }, [intl, load, permission, resourceId, targetId]);

  const removeGrant = useCallback(async (id: number) => {
    await apiDeleteAccessGrant(id);
    await load();
  }, [load]);

  const handleCreateAi = useCallback(
    (event: React.SyntheticEvent<HTMLFormElement>) => {
      event.preventDefault();
      void createAi();
    },
    [createAi],
  );

  const openCreateModal = useCallback(() => {
    setCreateError('');
    setCreateModalOpen(true);
  }, []);

  const closeCreateModal = useCallback(() => {
    if (!busy) {
      setCreateError('');
      setCreateModalOpen(false);
    }
  }, [busy]);

  const handleCreateGrant = useCallback(
    (event: React.SyntheticEvent<HTMLFormElement>) => {
      event.preventDefault();
      void createGrant();
    },
    [createGrant],
  );

  const handleProfileChange = useCallback(
    (
      event: React.ChangeEvent<
        HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement
      >,
    ) => {
      const { name, value } = event.currentTarget;
      setProfile((current) => ({ ...current, [name]: value }));
    },
    [],
  );

  const handleAvatarChange = useCallback(
    (event: React.ChangeEvent<HTMLInputElement>) => {
      setAvatar(event.currentTarget.files?.[0]);
    },
    [],
  );

  const handleTargetIdChange = useCallback(
    (event: React.ChangeEvent<HTMLInputElement>) => {
      setTargetId(event.currentTarget.value);
    },
    [],
  );

  const handleResourceChange = useCallback(
    (event: React.ChangeEvent<HTMLSelectElement>) => {
      setResourceId(event.currentTarget.value);
    },
    [],
  );

  const handlePermissionChange = useCallback(
    (event: React.ChangeEvent<HTMLSelectElement>) => {
      setPermission(event.currentTarget.value as typeof permission);
    },
    [],
  );

  const handleRemoveGrant = useCallback(
    (event: React.MouseEvent<HTMLButtonElement>) => {
      void removeGrant(Number(event.currentTarget.value));
    },
    [removeGrant],
  );

  return (
    <Column bindToDocument={!multiColumn} label={intl.formatMessage(messages.title)}>
      <ColumnHeader showBackButton multiColumn={multiColumn} />
      <Scrollable>
        <div className={classes.hero}>
          <span className={classes.eyebrow}>
            <FormattedMessage {...messages.eyebrow} />
          </span>
          <h1>
            <FormattedMessage {...messages.title} />
          </h1>
          <p>
            <FormattedMessage {...messages.subtitle} />
          </p>
          <span className={classes.status}>
            <FormattedMessage
              {...(world?.status === 'active'
                ? messages.statusActive
                : messages.statusLoading)}
            />
          </span>
        </div>

        {error && <div className={classes.error}>{error}</div>}

        <section className={classes.section}>
          <div className={classes.sectionTitle}>
            <div>
              <h2>
                <FormattedMessage {...messages.companionsTitle} />
              </h2>
              <span>
                <FormattedMessage
                  {...messages.companionsCount}
                  values={{ count: accounts.length }}
                />
              </span>
            </div>
            <button
              type='button'
              className='button'
              onClick={openCreateModal}
            >
              <FormattedMessage {...messages.createCompanion} />
            </button>
          </div>
          <div className={classes.grid}>
            {accounts.map((account) => (
              <Link key={account.id} to={`/accounts/${account.id}`} className={classes.card}>
                <img src={account.avatar} alt='' />
                <div><strong>{account.display_name || account.username}</strong><small>@{account.acct}</small></div>
                <span className={classes.aiBadge}>AI</span>
              </Link>
            ))}
            {accounts.length === 0 && (
              <p className={classes.empty}>
                <FormattedMessage {...messages.emptyCompanions} />
              </p>
            )}
          </div>
        </section>

        <section className={classes.section}>
          <div className={classes.sectionTitle}>
            <h2>
              <FormattedMessage {...messages.trustedAccessTitle} />
            </h2>
            <span>
              <FormattedMessage
                {...messages.grantsCount}
                values={{ count: grants.length }}
              />
            </span>
          </div>
          <form className={classes.form} onSubmit={handleCreateGrant}>
            <input
              required
              inputMode='numeric'
              value={targetId}
              onChange={handleTargetIdChange}
              placeholder={intl.formatMessage(messages.recipientAccountId)}
              aria-label={intl.formatMessage(messages.recipientAccountId)}
            />
            <select
              required
              value={resourceId}
              onChange={handleResourceChange}
              aria-label={intl.formatMessage(messages.companionsTitle)}
            >
              <option value=''>
                {intl.formatMessage(messages.chooseAi)}
              </option>
              {accounts.map((account) => (
                <option key={account.id} value={account.id}>
                  {account.display_name || account.username}
                </option>
              ))}
            </select>
            <select
              value={permission}
              onChange={handlePermissionChange}
              aria-label={intl.formatMessage(messages.permissionInteract)}
            >
              <option value='view'>
                {intl.formatMessage(messages.permissionView)}
              </option>
              <option value='interact'>
                {intl.formatMessage(messages.permissionInteract)}
              </option>
              <option value='manage'>
                {intl.formatMessage(messages.permissionManage)}
              </option>
            </select>
            <button type='submit' className='button' disabled={busy || accounts.length === 0}>
              <FormattedMessage {...messages.authorize} />
            </button>
          </form>
          <div className={classes.grants}>
            {grants.map((grant) => (
              <div key={grant.id}>
                <span>
                  {intl.formatMessage(messages.grantSummary, {
                    targetId: grant.target_account_id,
                    resourceId: grant.resource_id,
                    permission: intl.formatMessage(
                      permissionMessage(grant.permission_level),
                    ),
                  })}
                </span>
                <button type='button' value={grant.id} onClick={handleRemoveGrant}>
                  <FormattedMessage {...messages.revoke} />
                </button>
              </div>
            ))}
            {grants.length === 0 && (
              <p className={classes.empty}>
                <FormattedMessage {...messages.emptyGrants} />
              </p>
            )}
          </div>
        </section>

        <section className={classes.privacyNote}>
          <strong>
            <FormattedMessage {...messages.privacyTitle} />
          </strong>
          <p>
            <FormattedMessage {...messages.privacyBody} />
          </p>
          <Link to={{ pathname: '/publish', state: { focusTarget: false } }} className='button'>
            <FormattedMessage {...messages.createPrivatePost} />
          </Link>
        </section>
      </Scrollable>
      {createModalOpen &&
        createPortal(
          <div className={classes.modalOverlay}>
            <button
              type='button'
              className={classes.modalBackdrop}
              aria-label={intl.formatMessage(messages.createModalCloseAria)}
              onClick={closeCreateModal}
            />
            <form
              className={classNames(
                'dialog-modal',
                'simple_form',
                classes.createModal,
              )}
              role='dialog'
              aria-modal='true'
              aria-labelledby='create-ai-title'
              onSubmit={handleCreateAi}
            >
              <div className='dialog-modal__header'>
                <IconButton
                  className='dialog-modal__header__close'
                  title={intl.formatMessage({
                    id: 'lightbox.close',
                    defaultMessage: 'Close',
                  })}
                  icon='close'
                  iconComponent={CloseIcon}
                  onClick={closeCreateModal}
                  disabled={busy}
                />
                <NavigationFocusTarget
                  as='h1'
                  id='create-ai-title'
                  className='dialog-modal__header__title'
                >
                  <FormattedMessage {...messages.createModalTitle} />
                </NavigationFocusTarget>
              </div>

              <div className='dialog-modal__content'>
                <div className='dialog-modal__content__description'>
                  <FormattedMessage {...messages.createModalDescription} />
                </div>
                <div className='dialog-modal__content__form'>
                  {createError && (
                    <Callout variant='error'>{createError}</Callout>
                  )}
                  <TextInputField
                    required
                    name='username'
                    pattern='[A-Za-z0-9_]+'
                    value={profile.username}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldUsername)}
                    hint={intl.formatMessage(messages.fieldUsernameHint)}
                    placeholder='nova_ai'
                    autoComplete='off'
                  />
                  <TextInputField
                    required
                    name='displayName'
                    value={profile.displayName}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldDisplayName)}
                    placeholder='Nova'
                  />
                  <FormFieldWrapper
                    label={intl.formatMessage(messages.fieldAvatar)}
                  >
                    {(inputProps) => (
                      <input
                        {...inputProps}
                        key={avatarInputKey}
                        name='avatar'
                        type='file'
                        accept='image/png,image/jpeg,image/gif,image/webp'
                        onChange={handleAvatarChange}
                        className={classes.fileInput}
                      />
                    )}
                  </FormFieldWrapper>
                  <SelectField
                    name='role'
                    value={profile.role}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldRole)}
                  >
                    <option value='companion'>
                      {intl.formatMessage(messages.roleCompanion)}
                    </option>
                    <option value='mentor'>
                      {intl.formatMessage(messages.roleMentor)}
                    </option>
                    <option value='friend'>
                      {intl.formatMessage(messages.roleFriend)}
                    </option>
                    <option value='creative_partner'>
                      {intl.formatMessage(messages.roleCreativePartner)}
                    </option>
                  </SelectField>
                  <TextAreaField
                    required
                    name='note'
                    value={profile.note}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldProfile)}
                    hint={intl.formatMessage(messages.fieldProfileHint)}
                    placeholder={intl.formatMessage(
                      messages.fieldProfilePlaceholder,
                    )}
                    rows={3}
                  />
                  <TextAreaField
                    required
                    name='personality'
                    value={profile.personality}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldPersonality)}
                    hint={intl.formatMessage(messages.fieldPersonalityHint)}
                    placeholder={intl.formatMessage(
                      messages.fieldPersonalityPlaceholder,
                    )}
                    rows={3}
                  />
                  <TextInputField
                    name='interests'
                    value={profile.interests}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldInterests)}
                    placeholder='music, travel, technology'
                    required={false}
                  />
                  <TextInputField
                    name='speechStyle'
                    value={profile.speechStyle}
                    onChange={handleProfileChange}
                    label={intl.formatMessage(messages.fieldSpeechStyle)}
                    placeholder='Natural, concise, empathetic'
                    required={false}
                  />
                </div>
              </div>

              <div className='dialog-modal__content__actions'>
                <Button secondary disabled={busy} onClick={closeCreateModal}>
                  <FormattedMessage
                    id='confirmation_modal.cancel'
                    defaultMessage='Cancel'
                  />
                </Button>
                <Button type='submit' loading={busy} disabled={busy}>
                  <FormattedMessage {...messages.createSubmit} />
                </Button>
              </div>
            </form>
          </div>,
          document.body,
        )}
      <Helmet><title>{intl.formatMessage(messages.title)}</title><meta name='robots' content='noindex' /></Helmet>
    </Column>
  );
};

export default AiWorld;
