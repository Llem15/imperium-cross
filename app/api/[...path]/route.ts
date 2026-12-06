import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { backendApiUrl } from "@/features/api/backend-api";
import { decryptAuthorization } from "@/features/api/session-crypto";
import { sessionCookieName } from "@/features/api/session-cookie";

type RouteContext = { params: Promise<{ path: string[] }> };

async function proxy(request: Request, context: RouteContext) {
  const token = (await cookies()).get(sessionCookieName)?.value;
  if (!token) {
    return NextResponse.json({ error: "Inicia sesión para continuar." }, { status: 401 });
  }

  const authorization = decryptAuthorization(token);
  if (!authorization) {
    return NextResponse.json(
      { error: "La sesión expiró. Inicia sesión nuevamente." },
      { status: 401 },
    );
  }

  const { path } = await context.params;
  if (!path.length || path.some((segment) => segment === "." || segment === "..")) {
    return NextResponse.json({ error: "Ruta API inválida." }, { status: 404 });
  }
  const method = request.method.toUpperCase();
  if (method !== "GET" && method !== "HEAD") {
    const origin = request.headers.get("origin");
    if (origin !== new URL(request.url).origin) {
      return NextResponse.json({ error: "Origen no permitido." }, { status: 403 });
    }
  }

  const backendPath = `/api/${path.map((segment) => encodeURIComponent(segment)).join("/")}`;
  const target = new URL(backendPath, backendApiUrl("/"));
  target.search = new URL(request.url).search;
  const headers = new Headers({ Authorization: authorization });
  for (const name of ["accept", "content-type"]) {
    const value = request.headers.get(name);
    if (value) headers.set(name, value);
  }

  const init: RequestInit = { method, headers, cache: "no-store" };
  if (method !== "GET" && method !== "HEAD") {
    const body = await request.arrayBuffer();
    if (body.byteLength > 0) init.body = body;
  }

  let backendResponse: Response;
  try {
    backendResponse = await fetch(target, init);
  } catch {
    return NextResponse.json(
      { error: "No se pudo conectar con el servidor. Inténtalo nuevamente en unos minutos." },
      { status: 503 },
    );
  }

  const responseHeaders = new Headers();
  for (const name of [
    "content-type",
    "content-disposition",
    "cache-control",
    "etag",
    "last-modified",
  ]) {
    const value = backendResponse.headers.get(name);
    if (value) responseHeaders.set(name, value);
  }
  responseHeaders.set("Cache-Control", "no-store");
  return new Response(backendResponse.body, {
    status: backendResponse.status,
    headers: responseHeaders,
  });
}

export const GET = proxy;
export const POST = proxy;
export const PUT = proxy;
export const PATCH = proxy;
export const DELETE = proxy;
