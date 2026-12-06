import { describe, expect, it } from "vitest";
import {
  confirmationMessage,
  getApprovalCode,
  parseApiMemberships,
  shortDate,
} from "./membership-api-model";

const membership = {
  idMembresia: 3,
  idCliente: 1,
  nombres: "Melani",
  apellidos: "Cliente",
  idPlan: 4,
  nombrePlan: "Plan Básico",
  fechaInicio: "2026-09-27",
  fechaFin: "2026-10-27",
  estadoMembresia: "Vencida",
  idPago: 3,
  monto: 39.99,
  metodoPago: "Yape",
  estadoPago: "Pagado",
  codigoOperacion: "IC-0123456789ABCDEF0123456789ABCDEF",
};

describe("API membership mapping", () => {
  it("shows only six-digit approval codes", () => {
    expect(getApprovalCode("482061")).toBe("482061");
    expect(getApprovalCode("IC-0123456789ABCDEF0123456789ABCDEF")).toBeNull();
    expect(getApprovalCode(null)).toBeNull();
  });

  it("accepts a SQL-backed membership and payment", () => {
    expect(parseApiMemberships([membership])).toEqual([membership]);
  });

  it("accepts a legacy membership without a payment", () => {
    expect(
      parseApiMemberships([
        {
          ...membership,
          idPago: null,
          monto: null,
          metodoPago: null,
          estadoPago: null,
          codigoOperacion: null,
        },
      ]),
    ).toHaveLength(1);
  });

  it("rejects malformed dates and statuses", () => {
    expect(() => parseApiMemberships([{ ...membership, fechaFin: "27/10/2026" }])).toThrow(
      "La respuesta de matrículas no tiene el formato esperado.",
    );
    expect(() => parseApiMemberships([{ ...membership, estadoPago: "Desconocido" }])).toThrow(
      "La respuesta de matrículas no tiene el formato esperado.",
    );
  });

  it("accepts scheduled and cancelled memberships", () => {
    expect(
      parseApiMemberships([
        { ...membership, estadoMembresia: "Programada" },
        { ...membership, estadoMembresia: "Cancelada" },
      ]),
    ).toHaveLength(2);
  });

  it("accepts a legacy payment without a reference", () => {
    expect(parseApiMemberships([{ ...membership, codigoOperacion: null }])).toHaveLength(1);
  });

  it("formats dates in short Peruvian format", () => {
    expect(shortDate("2026-12-05")).toBe("05/12/26");
    expect(shortDate("2027-01-04T00:00:00")).toBe("04/01/27");
  });

  it("explains which pending schedules were reserved when a payment is confirmed", () => {
    expect(confirmationMessage(0, [])).toBe(
      "Pago confirmado; la membresía queda activa o programada según su fecha de inicio.",
    );
    expect(confirmationMessage(2, ["Viernes 18:00"])).toContain(
      "Se reservaron 2 horarios elegidos en la inscripción. Sin cupo: Viernes 18:00.",
    );
  });
});
