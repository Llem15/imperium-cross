import { describe, expect, it } from "vitest";
import { parseRegistrationOptions } from "./registration-data";

describe("opciones de inscripción del backend", () => {
  it("agrupa los horarios por día (lunes a sábado) en formato HH:MM", () => {
    const options = parseRegistrationOptions({
      disponibilidad: [
        { diaSemana: 1, horaInicio: "19:00:00" },
        { diaSemana: 1, horaInicio: "07:00:00" },
        { diaSemana: 6, horaInicio: "09:00:00" },
        { diaSemana: 7, horaInicio: "09:00:00" },
      ],
      sesionesPorPlan: { basico: 1, premium: 2, pro: 4 },
    });

    expect(options.availability[1]).toEqual(["07:00", "19:00"]);
    expect(options.availability[3]).toEqual([]);
    expect(options.availability[6]).toEqual(["09:00"]);
    expect(Object.keys(options.availability)).toEqual(["1", "2", "3", "4", "5", "6"]);
    expect(options.sessionsByPlan).toEqual({ basico: 1, premium: 2, pro: 4 });
  });

  it("un plan sin sesiones configuradas no cubre ningún horario", () => {
    const options = parseRegistrationOptions({ disponibilidad: [], sesionesPorPlan: { pro: 4 } });
    expect(options.sessionsByPlan).toEqual({ basico: 0, premium: 0, pro: 4 });
  });

  it("rechaza respuestas sin el formato esperado", () => {
    expect(() => parseRegistrationOptions({ error: "x" })).toThrow();
  });
});
