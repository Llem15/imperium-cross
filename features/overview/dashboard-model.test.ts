import { describe, expect, it } from "vitest";
import {
  activeClientsOn,
  addDays,
  endingBetween,
  incomeBars,
  lastDay,
  monthName,
} from "./dashboard-model";

const memberships = [
  {
    idCliente: 1,
    fechaInicio: "2026-10-01",
    fechaFin: "2026-10-31",
    estadoMembresia: "Vencida",
    estadoPago: "Pagado",
  },
  {
    idCliente: 2,
    fechaInicio: "2026-10-20",
    fechaFin: "2026-11-19",
    estadoMembresia: "Vencida",
    estadoPago: "Pagado",
  },
  {
    idCliente: 3,
    fechaInicio: "2026-12-05",
    fechaFin: "2027-01-04",
    estadoMembresia: "Activa",
    estadoPago: "Pagado",
  },
  {
    idCliente: 4,
    fechaInicio: "2026-10-05",
    fechaFin: "2026-11-04",
    estadoMembresia: "Pendiente",
    estadoPago: "Pendiente",
  },
];

describe("dashboard model", () => {
  it("builds the last 12 months ending in the current one", () => {
    const bars = incomeBars("2026-12-06", [
      { anio: 2026, mes: 10, total: 699.9 },
      { anio: 2026, mes: 1, total: 10 },
    ]);
    expect(bars).toHaveLength(12);
    expect(bars[0]).toMatchObject({ key: "2026-01", label: "Ene", amount: 10 });
    expect(bars[9]).toMatchObject({ key: "2026-10", name: "octubre 2026", amount: 699.9 });
    expect(bars[11].key).toBe("2026-12");
    expect(incomeBars("2027-02-01", [])[0].key).toBe("2026-03");
  });

  it("knows month names and last days", () => {
    expect(monthName("2026-09")).toBe("setiembre 2026");
    expect(lastDay("2026-11")).toBe("2026-11-30");
    expect(lastDay("2028-02")).toBe("2028-02-29");
    expect(addDays("2026-12-28", 7)).toBe("2027-01-04");
  });

  it("counts paid memberships active on a date and the ones ending in a range", () => {
    expect(activeClientsOn("2026-10-31", memberships)).toBe(2);
    expect(activeClientsOn("2026-11-30", memberships)).toBe(0);
    expect(activeClientsOn("2026-12-06", memberships)).toBe(1);
    expect(endingBetween("2026-11-01", "2026-11-30", memberships)).toBe(1);
  });
});
