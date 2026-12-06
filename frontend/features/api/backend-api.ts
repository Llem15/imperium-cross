import "server-only";

const backendBaseUrl = (process.env.BACKEND_API_BASE_URL ?? "http://127.0.0.1:8080").replace(
  /\/+$/,
  "",
);

export function backendApiUrl(path: string) {
  return `${backendBaseUrl}${path}`;
}
