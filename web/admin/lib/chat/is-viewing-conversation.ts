export function isViewingConversation(pathname: string, search: string, openPath: string, selectedParam: string, conversationId: string): boolean {
  return pathname === openPath && new URLSearchParams(search).get(selectedParam) === conversationId;
}
