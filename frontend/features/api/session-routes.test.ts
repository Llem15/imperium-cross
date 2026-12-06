import { describe, expect, it } from "vitest";
import { internalSection, sessionRedirect } from "./session-routes";

describe("session routes", () => {
  it("recognizes the internal sections", () => {
    expect(internalSection("/admin")).toBe("admin");
    expect(internalSection("/socio/perfil")).toBe("socio");
    expect(internalSection("/login")).toBeNull();
    expect(internalSection("/administracion")).toBeNull();
  });

  it("sends visitors without a session to the login page", () => {
    expect(sessionRedirect("/admin/usuarios", null)).toBe("/login");
    expect(sessionRedirect("/socio/mi-rutina", "ROLE_UNKNOWN")).toBe("/login");
    expect(sessionRedirect("/login", null)).toBeNull();
  });

  it("keeps each role inside its own section", () => {
    expect(sessionRedirect("/admin/usuarios", "ROLE_ADMIN")).toBeNull();
    expect(sessionRedirect("/admin", "ROLE_MEMBER")).toBe("/socio/mi-rutina");
    expect(sessionRedirect("/socio/pagos", "ROLE_RECEPTION")).toBe("/recepcion/clientes");
  });

  it("does not show the login page while a session is open", () => {
    expect(sessionRedirect("/login", "ROLE_ADMIN")).toBe("/admin");
    expect(sessionRedirect("/login", "ROLE_TRAINER")).toBe("/entrenador/clientes");
  });
});
