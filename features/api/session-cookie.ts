import "server-only";
import { sessionTtlSeconds } from "./session-crypto";

export { sessionCookieName } from "./session-crypto";
export const sessionCookieOptions = {
  httpOnly: true,
  secure: process.env.NODE_ENV === "production",
  sameSite: "lax" as const,
  path: "/",
  maxAge: sessionTtlSeconds,
};
