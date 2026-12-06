import { describe, expect, it } from "vitest";
import { isValidNewPassword } from "./password-rules";

describe("nueva contraseña", () => {
  it("exige letras y números, de 8 a 72 caracteres", () => {
    expect(isValidNewPassword("Ñandú2026")).toBe(true);
    expect(isValidNewPassword("solo-letras")).toBe(false);
    expect(isValidNewPassword("12345678")).toBe(false);
    expect(isValidNewPassword("Ab1")).toBe(false);
  });
});
