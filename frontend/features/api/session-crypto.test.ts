import { afterEach, describe, expect, it, vi } from "vitest";
import { decryptAuthorization, decryptSession, encryptSession } from "./session-crypto";

const originalKey = process.env.APP_AUTH_SESSION_KEY;
const session = {
  authorization: "Basic dXNlcjpwYXNz",
  email: "lucia@example.com",
  role: "ROLE_MEMBER",
};

afterEach(() => {
  if (originalKey === undefined) delete process.env.APP_AUTH_SESSION_KEY;
  else process.env.APP_AUTH_SESSION_KEY = originalKey;
  vi.useRealTimers();
});

describe("API session encryption", () => {
  it("encrypts credentials and only returns them before the session expires", () => {
    process.env.APP_AUTH_SESSION_KEY = Buffer.alloc(32, 7).toString("base64");
    vi.useFakeTimers();
    vi.setSystemTime(new Date("2026-01-01T00:00:00Z"));

    const token = encryptSession(session);
    expect(token).not.toContain("dXNlcjpwYXNz");
    expect(decryptSession(token)).toEqual(session);
    expect(decryptAuthorization(token)).toBe("Basic dXNlcjpwYXNz");

    vi.setSystemTime(new Date("2026-01-01T09:00:00Z"));
    expect(decryptSession(token)).toBeNull();
  });

  it("rejects a tampered token", () => {
    process.env.APP_AUTH_SESSION_KEY = Buffer.alloc(32, 7).toString("base64");
    const token = encryptSession(session);
    const tampered = `${token.startsWith("A") ? "B" : "A"}${token.slice(1)}`;

    expect(decryptSession(tampered)).toBeNull();
  });

  it("requires a 32-byte server key", () => {
    process.env.APP_AUTH_SESSION_KEY = "not-a-session-key";
    expect(() => encryptSession(session)).toThrow(
      "APP_AUTH_SESSION_KEY debe contener 32 bytes en Base64.",
    );
  });
});
