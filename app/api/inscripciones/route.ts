import { backendApiUrl } from "@/features/api/backend-api";
import { NextResponse } from "next/server";

const maxRequestBytes = 4096;

export async function POST(request: Request) {
  const origin = request.headers.get("origin");
  if (!origin || origin !== new URL(request.url).origin) {
    return NextResponse.json({ error: "Origen no permitido." }, { status: 403 });
  }

  if (!request.headers.get("content-type")?.toLowerCase().includes("application/json")) {
    return NextResponse.json({ error: "Se requiere una solicitud JSON." }, { status: 415 });
  }

  const contentLength = Number(request.headers.get("content-length"));
  if (Number.isFinite(contentLength) && contentLength > maxRequestBytes) {
    return NextResponse.json({ error: "La solicitud es demasiado grande." }, { status: 413 });
  }

  const body = await request.arrayBuffer();
  if (body.byteLength > maxRequestBytes) {
    return NextResponse.json({ error: "La solicitud es demasiado grande." }, { status: 413 });
  }

  let backendResponse: Response;
  try {
    backendResponse = await fetch(backendApiUrl("/api/inscripciones"), {
      method: "POST",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
      },
      body,
      cache: "no-store",
    });
  } catch {
    return NextResponse.json(
      { error: "No se pudo conectar con el servidor. Inténtalo nuevamente en unos minutos." },
      { status: 503 },
    );
  }

  const headers = new Headers();
  const contentType = backendResponse.headers.get("content-type");
  if (contentType) headers.set("Content-Type", contentType);
  headers.set("Cache-Control", "no-store");

  return new Response(backendResponse.body, {
    status: backendResponse.status,
    headers,
  });
}
