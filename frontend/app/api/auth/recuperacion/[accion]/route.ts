import { backendApiUrl } from "@/features/api/backend-api";
import { NextResponse } from "next/server";

// Proxy público de "Olvidé mi contraseña": solo estas dos acciones, mismo origen y JSON pequeño.
const actions = new Set(["solicitar", "restablecer"]);
const maxRequestBytes = 2048;

type RouteContext = { params: Promise<{ accion: string }> };

export async function POST(request: Request, context: RouteContext) {
  const { accion } = await context.params;
  if (!actions.has(accion)) {
    return NextResponse.json({ error: "Ruta no válida." }, { status: 404 });
  }

  const origin = request.headers.get("origin");
  if (!origin || origin !== new URL(request.url).origin) {
    return NextResponse.json({ error: "Origen no permitido." }, { status: 403 });
  }
  if (!request.headers.get("content-type")?.toLowerCase().includes("application/json")) {
    return NextResponse.json({ error: "Se requiere una solicitud JSON." }, { status: 415 });
  }
  const body = await request.arrayBuffer();
  if (body.byteLength > maxRequestBytes) {
    return NextResponse.json({ error: "La solicitud es demasiado grande." }, { status: 413 });
  }

  let backendResponse: Response;
  try {
    backendResponse = await fetch(backendApiUrl(`/api/auth/recuperacion/${accion}`), {
      method: "POST",
      headers: { Accept: "application/json", "Content-Type": "application/json" },
      body,
      cache: "no-store",
    });
  } catch {
    return NextResponse.json(
      { error: "No se pudo conectar con el servidor. Inténtalo nuevamente en unos minutos." },
      { status: 503 },
    );
  }

  const headers = new Headers({ "Cache-Control": "no-store" });
  const contentType = backendResponse.headers.get("content-type");
  if (contentType) headers.set("Content-Type", contentType);
  return new Response(backendResponse.body, { status: backendResponse.status, headers });
}
