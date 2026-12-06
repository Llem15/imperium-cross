// Opciones reales del flujo público: horarios con cupo (HorarioEntrenador menos las sesiones ya
// reservadas) y sesiones semanales de cada plan (PlanMembresia.horas_entrenamiento_semana).
import { plans } from "../landing-content";
import { weekdays } from "./registration-model";
import type {
  PlanSessions,
  RegistrationOptions,
  Weekday,
  WeeklyAvailability,
} from "./registration-model";

export function parseRegistrationOptions(value: unknown): RegistrationOptions {
  const body = (typeof value === "object" && value !== null ? value : {}) as Record<
    string,
    unknown
  >;
  if (!Array.isArray(body.disponibilidad) || typeof body.sesionesPorPlan !== "object") {
    throw new Error("Las opciones de inscripción no tienen el formato esperado.");
  }

  const availability = Object.fromEntries(
    weekdays.map((day) => [day.id, [] as string[]]),
  ) as Record<Weekday, string[]>;
  for (const slot of body.disponibilidad as unknown[]) {
    const { diaSemana, horaInicio } = (slot ?? {}) as Record<string, unknown>;
    if (typeof horaInicio !== "string" || !/^\d{2}:\d{2}/.test(horaInicio)) continue;
    const start = horaInicio.slice(0, 5);
    const day = (availability as Record<number, string[] | undefined>)[Number(diaSemana)];
    if (day && !day.includes(start)) day.push(start);
  }
  for (const starts of Object.values(availability)) starts.sort();

  const counts = (body.sesionesPorPlan ?? {}) as Record<string, unknown>;
  const sessionsByPlan = Object.fromEntries(
    plans.map((plan) => {
      const count = counts[plan.id];
      return [plan.id, typeof count === "number" && count > 0 ? count : 0];
    }),
  ) as PlanSessions;

  return { availability: availability satisfies WeeklyAvailability, sessionsByPlan };
}

export async function getRegistrationOptions(): Promise<RegistrationOptions> {
  const response = await fetch("/api/inscripciones/opciones", {
    headers: { Accept: "application/json" },
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return parseRegistrationOptions(await response.json());
}
