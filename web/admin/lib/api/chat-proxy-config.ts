export type ChatProxyConfig = {
  backendBase: string;
  isAllowed: (method: string, segments: string[]) => boolean;
};
