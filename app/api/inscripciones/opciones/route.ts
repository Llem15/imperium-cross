import { backendApiUrl } from "@/features/api/backend-api";
import { NextResponse } from "next/server";

// Público: horarios con cupo y sesiones por plan para el formulario de inscripción.
export async function GET() {
  let backendResponse: Response;
  try {
    backendResponse = await fetch(backendApiUrl("/api/inscripciones/opciones"), {
      headers: { Accept: "application/json" },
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
