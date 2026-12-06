import { describe, expect, it } from "vitest";
import { inscriptionErrorMessage, parseInscriptionResult } from "./registration-api";

describe("API de inscripción", () => {
  it("accepts a paid registration with a six-digit approval code", () => {
    const result = {
      idPago: 18,
      codigoAprobacion: "482061",
      estadoPago: "Pagado",
    };

    expect(parseInscriptionResult(result)).toEqual(result);
  });

  it("accepts a pending cash payment without an approval code", () => {
    expect(
      parseInscriptionResult({
        idPago: 18,
        codigoAprobacion: null,
        estadoPago: "Pendiente",
      }),
    ).toEqual({ idPago: 18, codigoAprobacion: null, estadoPago: "Pendiente" });
  });

  it("rejects a malformed approval code or inconsistent payment status", () => {
    expect(() =>
      parseInscriptionResult({
        idPago: 18,
        codigoAprobacion: "12A456",
        estadoPago: "Pagado",
      }),
    ).toThrow("La respuesta de inscripción no tiene el formato esperado.");
  });

  it("shows a backend validation message", () => {
    expect(inscriptionErrorMessage({ detail: "El DNI ya está registrado." }, 409)).toBe(
      "El DNI ya está registrado.",
    );
  });
});
