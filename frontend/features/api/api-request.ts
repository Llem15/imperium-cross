import { apiBaseUrl } from "./api-base-url";

/** Error de la API con el mensaje legible que devolvió el backend (detail/message/error). */
export class ApiError extends Error {
  constructor(
    message: string,
    readonly status: number,
  ) {
    super(message);
    this.name = "ApiError";
  }
}

export function apiErrorMessage(body: unknown, status: number) {
  if (typeof body === "object" && body !== null) {
    const record = body as Record<string, unknown>;
    for (const key of ["detail", "message", "error"]) {
      const value = record[key];
      if (typeof value === "string" && value.trim()) return value;
    }
  }
  return `No se pudo completar la solicitud (HTTP ${status}).`;
}

/**
 * Mensaje para mostrar cuando `response` no es ok: el motivo que explica el backend (por ejemplo
 * "Este cliente ya tiene un pago pendiente…") o, si no lo envía, `fallback` con el código HTTP.
 */
export async function responseErrorMessage(response: Response, fallback: string) {
  const body: unknown = await response.json().catch(() => null);
  const message = apiErrorMessage(body, response.status);
  return message.startsWith("No se pudo completar la solicitud")
    ? `${fallback} (HTTP ${response.status}).`
    : message;
}

/** fetch a la API del mismo origen que devuelve el JSON o lanza ApiError. */
export async function apiRequest<T>(path: string, init: RequestInit = {}): Promise<T> {
  const headers = new Headers(init.headers);
  headers.set("Accept", "application/json");
  if (init.body !== undefined && !headers.has("Content-Type")) {
    headers.set("Content-Type", "application/json");
  }
  const response = await fetch(`${apiBaseUrl}${path}`, { ...init, headers });
  let body: unknown = null;
  if (response.status !== 204) {
    try {
      body = await response.json();
    } catch {
      body = null;
    }
  }
  if (!response.ok) throw new ApiError(apiErrorMessage(body, response.status), response.status);
  return body as T;
}
