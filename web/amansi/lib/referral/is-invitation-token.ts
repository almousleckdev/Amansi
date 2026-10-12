const INVITATION_TOKEN = /^[A-Za-z0-9_-]{40,120}$/;

export function isInvitationToken(value: string): boolean {
  return INVITATION_TOKEN.test(value);
}
