import { describe, expect, it } from "vitest";
import { resolveLoginEmail } from "./login-account-aliases";

describe("resolveLoginEmail", () => {
  it("maps existing profile usernames to their database email", () => {
    expect(resolveLoginEmail("  LIN.ADMIN ")).toBe("lin.admin@imperiumcross.com");
    expect(resolveLoginEmail("milagros@recepcion.com")).toBe(
      "milagros.recepcion@imperiumcross.com",
    );
  });

  it("leaves other database emails available for direct authentication", () => {
    expect(resolveLoginEmail("juan.perez@gmail.com")).toBe("juan.perez@gmail.com");
  });
});
