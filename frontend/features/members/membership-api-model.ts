export type ApiMembership = {
  idMembresia: number;
  idCliente: number;
  nombres: string;
  apellidos: string;
  idPlan: number;
  nombrePlan: string;
  fechaInicio: string;
  fechaFin: string;
  estadoMembresia: "Activa" | "Pendiente" | "Programada" | "Vencida" | "Cancelada";
  idPago: number | null;
  monto: number | null;
  metodoPago: string | null;
  estadoPago: "Pagado" | "Pendiente" | "Anulado" | null;
  codigoOperacion: string | null;
};

function isDate(value: unknown): value is string {
  return typeof value === "string" && /^\d{4}-\d{2}-\d{2}$/.test(value);
}

export function getApprovalCode(value: string | null) {
  return value !== null && /^\d{6}$/.test(value) ? value : null;
}

function isApiMembership(value: unknown): value is ApiMembership {
  if (typeof value !== "object" || value === null) return false;
  const membership = value as Record<string, unknown>;
  return (
    Number.isInteger(membership.idMembresia) &&
    Number.isInteger(membership.idCliente) &&
    typeof membership.nombres === "string" &&
    typeof membership.apellidos === "string" &&
    Number.isInteger(membership.idPlan) &&
    typeof membership.nombrePlan === "string" &&
    isDate(membership.fechaInicio) &&
    isDate(membership.fechaFin) &&
    ["Activa", "Pendiente", "Programada", "Vencida", "Cancelada"].includes(
      String(membership.estadoMembresia),
    ) &&
    (membership.idPago === null || Number.isInteger(membership.idPago)) &&
    (membership.monto === null || typeof membership.monto === "number") &&
    (membership.metodoPago === null || typeof membership.metodoPago === "string") &&
    (membership.codigoOperacion === null || typeof membership.codigoOperacion === "string") &&
    (membership.estadoPago === null ||
      ["Pagado", "Pendiente", "Anulado"].includes(String(membership.estadoPago)))
  );
}

export function parseApiMemberships(value: unknown): ApiMembership[] {
  if (!Array.isArray(value) || !value.every(isApiMembership)) {
    throw new Error("La respuesta de matrículas no tiene el formato esperado.");
  }
  return value;
}

/** "2026-12-05" → "05/12/26", sin depender de la zona horaria del navegador. */
export function shortDate(value: string) {
  const [year, month, day] = value.slice(0, 10).split("-");
  return year && month && day ? `${day}/${month}/${year.slice(2)}` : value;
}

/**
 * Mensaje al confirmar un pago. Si era una inscripción en efectivo, sus horarios se reservan en
 * ese momento; los que ya no tenían cupo se informan para asignarlos en Reservas.
 */
export function confirmationMessage(reserved: number, withoutRoom: readonly string[]) {
  const parts = [
    "Pago confirmado; la membresía queda activa o programada según su fecha de inicio.",
  ];
  if (reserved > 0) {
    parts.push(
      reserved === 1
        ? "Se reservó 1 horario elegido en la inscripción."
        : `Se reservaron ${reserved} horarios elegidos en la inscripción.`,
    );
  }
  if (withoutRoom.length > 0) {
    parts.push(`Sin cupo: ${withoutRoom.join(", ")}. Asígnalos en Reservas.`);
  }
  return parts.join(" ");
}
