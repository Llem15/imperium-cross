import { describe, expect, it } from "vitest";
import { parseApiExercises, parseApiRoutines, prescriptionText } from "./routine-api-model";

const exercise = {
  idEjercicio: 4,
  nombreEjercicio: "Plancha",
  descripcionEjercicio: "Mantener posición estable",
  grupoMuscular: "Core",
  dificultad: "Basico",
};

const routine = {
  idRutina: 2,
  nombreRutina: "Definicion Muscular",
  nivel: "Avanzado",
  objetivo: "Definicion",
  descripcionRutina: "Rutina de definición",
  fechaCreacion: "2026-09-30",
  activo: true,
  ejercicios: [
    {
      idDetalle: 1,
      idEjercicio: 4,
      nombreEjercicio: "Plancha",
      series: null,
      repeticiones: null,
      tiempo: 60,
      descanso: 75,
    },
  ],
  clientesAsignados: ["María Pérez"],
};

describe("API routine mapping", () => {
  it("accepts the SQL exercise and time-based routine contract", () => {
    expect(parseApiExercises([exercise])).toEqual([exercise]);
    expect(parseApiRoutines([routine])).toEqual([routine]);
  });

  it("rejects malformed or incomplete routine details", () => {
    expect(() => parseApiExercises([{ ...exercise, idEjercicio: "4" }])).toThrow(
      "La respuesta de ejercicios no tiene el formato esperado.",
    );
    expect(() =>
      parseApiRoutines([
        {
          ...routine,
          ejercicios: [{ ...routine.ejercicios[0], tiempo: null }],
        },
      ]),
    ).toThrow("La respuesta de rutinas no tiene el formato esperado.");
  });

  it("accepts interval prescriptions (series × time) like the backend", () => {
    const burpee = { ...routine.ejercicios[0], series: 3, tiempo: 60 };
    expect(parseApiRoutines([{ ...routine, ejercicios: [burpee] }])).toHaveLength(1);
    expect(() =>
      parseApiRoutines([{ ...routine, ejercicios: [{ ...burpee, repeticiones: 12 }] }]),
    ).toThrow();
  });

  it("formats every prescription type", () => {
    expect(prescriptionText({ series: 3, repeticiones: 12, tiempo: null })).toBe("3×12");
    expect(prescriptionText({ series: 3, repeticiones: null, tiempo: 60 })).toBe("3×60 s");
    expect(prescriptionText({ series: null, repeticiones: null, tiempo: 45 })).toBe("45 s");
  });
});
