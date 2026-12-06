import type { PaymentMethod } from "@/mocks/internal-data";

/** Respuestas de /api/socio/* (ver backend/.../portal). */
export type MemberMembership = {
  idMembresia: number;
  idPlan: number;
  nombrePlan: string;
  precio: number;
  duracionDias: number;
  planActivo: boolean;
  fechaInicio: string;
  fechaFin: string;
  estado: string;
};

/** Entrenador de la rutina activa del socio. */
export type MemberTrainer = {
  nombre: string;
  correo: string;
  telefono: string | null;
  rutina: string;
  desde: string;
};

/** Nota de seguimiento que el entrenador dejó al socio. */
export type MemberNote = { idNota: number; fecha: string; nota: string; entrenador: string };

export type MemberProfileData = {
  idCliente: number;
  nombres: string;
  apellidos: string;
  correo: string;
  telefono: string | null;
  dni: string;
  objetivo: string | null;
  fechaRegistro: string;
  tieneFoto: boolean;
  membresia: MemberMembership | null;
  entrenador: MemberTrainer | null;
  asistenciasMes: number;
  asistenciasTotal: number;
  ultimaAsistencia: string | null;
};

export type MemberPaymentRow = {
  idPago: number;
  fechaPago: string | null;
  nombrePlan: string;
  monto: number;
  metodoPago: string;
  estadoPago: string;
  codigoOperacion: string | null;
  fechaInicio: string;
  fechaFin: string;
};

export type RenewalResult = {
  idPago: number;
  codigoAprobacion: string;
  fechaInicio: string;
  fechaFin: string;
};

export type BadgeStatus = "active" | "pending" | "expired";

/** Estado de membresía de SQL → insignia del panel. */
export function membershipBadge(estado: string | undefined): {
  status: BadgeStatus;
  label: string;
} {
  switch (estado) {
    case "Activa":
      return { status: "active", label: "Activa" };
    case "Programada":
      return { status: "pending", label: "Programada" };
    case "Pendiente":
      return { status: "pending", label: "Pendiente de pago" };
    case "Vencida":
      return { status: "expired", label: "Vencida" };
    case "Cancelada":
      return { status: "expired", label: "Cancelada" };
    default:
      return { status: "pending", label: "Sin membresía" };
  }
}

const methodsBySql: Record<string, PaymentMethod> = {
  Tarjeta: "card",
  Yape: "yape",
  Efectivo: "cash",
};

export function paymentMethodFromSql(value: string): PaymentMethod {
  return methodsBySql[value] ?? "cash";
}

/** "2026-09-27T10:30:00" → "2026-09-27". */
export function datePart(value: string | null | undefined) {
  return value ? value.slice(0, 10) : "—";
}

export function centsFrom(amount: number) {
  return Math.round(amount * 100);
}

/** Respuesta de /api/socio/horarios: un horario semanal activo del socio. */
export type MemberScheduleRow = {
  idReserva: number;
  diaSemana: number;
  horaInicio: string;
  entrenador: string;
  proximaSesion: string | null;
  sesionesPendientes: number;
};

const weekdayNames = ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"];

/** 1 = lunes … 7 = domingo (mismo formato que dbo.ReservaEntrenamiento.dia_semana). */
export function weekdayName(day: number) {
  return weekdayNames[day - 1] ?? "—";
}

/** "19:00:00" → "19:00 – 20:00" (las sesiones duran 60 minutos). */
export function sessionRange(start: string) {
  const [hours = "0", minutes = "00"] = start.split(":");
  const end = `${String((Number(hours) + 1) % 24).padStart(2, "0")}:${minutes}`;
  return `${hours.padStart(2, "0")}:${minutes} – ${end}`;
}
