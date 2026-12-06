import { describe, expect, it } from "vitest";
import { priceToCents } from "./registration-payment-model";

describe("montos de inscripción", () => {
  it("convierte precios a céntimos", () => {
    expect(priceToCents("69.99")).toBe(6999);
    expect(priceToCents("39.99")).toBe(3999);
  });
});
