import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";

export const sessionTtlSeconds = 8 * 60 * 60;
/** Nombre de la cookie de sesión (aquí y no en session-cookie para que proxy.ts pueda leerla). */
export const sessionCookieName = "imperium_session";

/** Lo que guarda la cookie cifrada: credenciales para el backend y a quién pertenecen. */
export type SessionData = { authorization: string; email: string; role: string };

function sessionKey() {
  const encoded = process.env.APP_AUTH_SESSION_KEY;
  if (!encoded) throw new Error("APP_AUTH_SESSION_KEY no está configurada.");
  const key = Buffer.from(encoded, "base64");
  if (key.length !== 32) throw new Error("APP_AUTH_SESSION_KEY debe contener 32 bytes en Base64.");
  return key;
}

export function encryptSession(data: SessionData) {
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", sessionKey(), iv);
  const session = JSON.stringify({ ...data, expiresAt: Date.now() + sessionTtlSeconds * 1000 });
  const ciphertext = Buffer.concat([cipher.update(session, "utf8"), cipher.final()]);
  const tag = cipher.getAuthTag();
  return Buffer.concat([iv, tag, ciphertext]).toString("base64url");
}

/** Devuelve la sesión si la cookie es auténtica y no ha vencido; si no, null. */
export function decryptSession(token: string): SessionData | null {
  const payload = Buffer.from(token, "base64url");
  if (payload.length < 28) return null;
  try {
    const iv = payload.subarray(0, 12);
    const tag = payload.subarray(12, 28);
    const ciphertext = payload.subarray(28);
    const decipher = createDecipheriv("aes-256-gcm", sessionKey(), iv);
    decipher.setAuthTag(tag);
    const plaintext = Buffer.concat([decipher.update(ciphertext), decipher.final()]).toString(
      "utf8",
    );
    const session: unknown = JSON.parse(plaintext);
    if (
      typeof session !== "object" ||
      session === null ||
      !("authorization" in session) ||
      typeof session.authorization !== "string" ||
      !session.authorization.startsWith("Basic ") ||
      !("email" in session) ||
      typeof session.email !== "string" ||
      !("role" in session) ||
      typeof session.role !== "string" ||
      !("expiresAt" in session) ||
      typeof session.expiresAt !== "number" ||
      session.expiresAt <= Date.now()
    ) {
      return null;
    }
    return { authorization: session.authorization, email: session.email, role: session.role };
  } catch {
    return null;
  }
}

export function decryptAuthorization(token: string): string | null {
  return decryptSession(token)?.authorization ?? null;
}
