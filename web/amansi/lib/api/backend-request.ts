export type BackendRequest = {
  method?: "GET" | "POST" | "PUT";
  body?: unknown;
  token?: string;
};
