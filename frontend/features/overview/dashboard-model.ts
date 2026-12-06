/** Cálculos del dashboard de Administración para el mes elegido (sin depender de la zona horaria). */

export const monthLabels = [
  "Ene",
  "Feb",
  "Mar",
  "Abr",
  "May",
  "Jun",
  "Jul",
  "Ago",
  "Sep",
  "Oct",
  "Nov",
  "Dic",
];

const monthNames = [
  "enero",
  "febrero",
  "marzo",
  "abril",
  "mayo",
  "junio",
  "julio",
  "agosto",
  "setiembre",
  "octubre",
  "noviembre",
  "diciembre",
];

export type MonthlyIncome = { anio: number; mes: number; total: number };
export type MonthBar = { key: string; label: string; name: string; amount: number };
export type DashboardMembership = {
  idCliente: number;
  fechaInicio: string;
  fechaFin: string;
  estadoMembresia: string;
  estadoPago: string | null;
};

/** "2026-10" para el año y mes (1-12). */
export const monthKey = (year: number, month: number) =>
  `${year}-${String(month).padStart(2, "0")}`;

/** "2026-10" → "octubre 2026". */
export function monthName(key: string) {
  const [year, month] = key.split("-").map(Number);
  return `${monthNames[month - 1]} ${year}`;
}

/** Último día del mes "2026-10" → "2026-10-31". */
export function lastDay(key: string) {
  const [year, month] = key.split("-").map(Number);
  const day = new Date(Date.UTC(year, month, 0)).getUTCDate();
  return `${key}-${String(day).padStart(2, "0")}`;
}

/** Los 12 meses que terminan en `today` (YYYY-MM-DD), con sus ingresos. */
export function incomeBars(today: string, income: readonly MonthlyIncome[]): MonthBar[] {
  const [year, month] = today.split("-").map(Number);
  return Array.from({ length: 12 }, (_, index) => {
    const date = new Date(Date.UTC(year, month - 12 + index, 1));
    const y = date.getUTCFullYear();
    const m = date.getUTCMonth() + 1;
    const row = income.find((item) => item.anio === y && item.mes === m);
    return {
      key: monthKey(y, m),
      label: monthLabels[m - 1],
      name: monthName(monthKey(y, m)),
      amount: Number(row?.total ?? 0),
    };
  });
}

const counts = (membership: DashboardMembership) =>
  membership.estadoPago === "Pagado" &&
  membership.estadoMembresia !== "Cancelada" &&
  membership.estadoMembresia !== "Pendiente";

/**
 * Clientes con una membresía pagada vigente en la fecha de referencia: hoy si es el mes en curso,
 * o el último día del mes si ya pasó.
 */
export function activeClientsOn(date: string, memberships: readonly DashboardMembership[]) {
  return new Set(
    memberships
      .filter((item) => counts(item) && item.fechaInicio <= date && item.fechaFin >= date)
      .map((item) => item.idCliente),
  ).size;
}

/** Membresías pagadas que terminan entre `from` y `to` (incluidos). */
export function endingBetween(
  from: string,
  to: string,
  memberships: readonly DashboardMembership[],
) {
  return memberships.filter((item) => counts(item) && item.fechaFin >= from && item.fechaFin <= to)
    .length;
}

/** Suma días a una fecha YYYY-MM-DD. */
export function addDays(date: string, days: number) {
  const [year, month, day] = date.split("-").map(Number);
  return new Date(Date.UTC(year, month - 1, day + days)).toISOString().slice(0, 10);
}
