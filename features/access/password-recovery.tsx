"use client";

import Image from "next/image";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useState } from "react";
import type { FormEvent, ReactNode } from "react";
import { apiErrorMessage } from "@/features/api/api-request";
import { isValidNewPassword } from "./password-rules";

const inputClasses =
  "mt-2.5 min-h-10 w-full rounded-control border border-muted bg-white px-3.75 py-2.5 text-sm focus:outline-2 focus:outline-brand-start";
const submitClasses =
  "mt-8 flex min-h-11.25 w-full cursor-pointer items-center justify-center rounded-media bg-linear-to-r/srgb from-brand-start to-brand-end p-2.5 font-bold text-white hover:brightness-95 disabled:cursor-wait disabled:opacity-70";

/** Misma tarjeta que el inicio de sesión. */
function AccessCard({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle: string;
  children: ReactNode;
}) {
  return (
    <main className="grid min-h-dvh place-items-center px-4 py-12">
      <div className="w-full max-w-[441px]">
        <section
          aria-labelledby="access-title"
          className="rounded-media border border-line bg-white p-15 max-sm:px-6 max-sm:py-10"
        >
          <Image
            src="/landing/logo-header.png"
            alt="Imperium Cross"
            width={120}
            height={120}
            className="mx-auto"
          />
          <h1 id="access-title" className="text-center text-2xl font-bold">
            {title}
          </h1>
          <p className="mt-2.5 text-center text-sm text-muted">{subtitle}</p>
          {children}
          <Link
            href="/login"
            className="mt-6 block text-center text-sm text-brand-start underline-offset-2 hover:underline"
          >
            Volver a iniciar sesión
          </Link>
        </section>
      </div>
    </main>
  );
}

async function postRecovery(action: "solicitar" | "restablecer", body: object) {
  const response = await fetch(`/api/auth/recuperacion/${action}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Accept: "application/json" },
    body: JSON.stringify(body),
  });
  const payload: unknown = await response.json().catch(() => null);
  if (!response.ok) throw new Error(apiErrorMessage(payload, response.status));
  const message = (payload as { mensaje?: unknown } | null)?.mensaje;
  return typeof message === "string" ? message : "";
}

/** Paso 1: pedir el enlace por correo. */
export function PasswordRecoveryRequest() {
  const [email, setEmail] = useState("");
  const [sent, setSent] = useState("");
  const [error, setError] = useState("");
  const [sending, setSending] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setSending(true);
    try {
      setSent(await postRecovery("solicitar", { correo: email.trim() }));
    } catch (cause) {
      setError(
        cause instanceof TypeError
          ? "No se pudo conectar con el servidor. Inténtalo nuevamente."
          : cause instanceof Error
            ? cause.message
            : "No se pudo enviar el enlace.",
      );
    } finally {
      setSending(false);
    }
  }

  return (
    <AccessCard
      title="¿Olvidaste tu contraseña?"
      subtitle="Escribe el correo de tu cuenta y te enviaremos un enlace para crear una nueva."
    >
      {sent ? (
        <p role="status" className="mt-10 rounded-control bg-brand-surface p-4 text-sm">
          {sent} Revisa también la carpeta de spam. El enlace vence en 30 minutos.
        </p>
      ) : (
        <form onSubmit={submit} className="mt-10">
          <label htmlFor="recovery-email" className="block font-bold">
            Correo electrónico
          </label>
          <input
            id="recovery-email"
            type="email"
            value={email}
            onChange={(event) => {
              setEmail(event.target.value);
              setError("");
            }}
            placeholder="correo@example.com"
            autoComplete="email"
            autoCapitalize="none"
            spellCheck={false}
            maxLength={50}
            required
            className={inputClasses}
          />
          {error && (
            <p role="alert" className="mt-3 text-caption text-brand-start">
              {error}
            </p>
          )}
          <button type="submit" disabled={sending} className={submitClasses}>
            {sending ? "Enviando…" : "Enviar enlace"}
          </button>
        </form>
      )}
    </AccessCard>
  );
}

/** Paso 2: crear la nueva contraseña con el enlace del correo (?token=…). */
export function PasswordReset() {
  const token = useSearchParams().get("token") ?? "";
  const [password, setPassword] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [done, setDone] = useState("");
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!isValidNewPassword(password)) {
      setError("Usa al menos 8 caracteres, con letras y números.");
      return;
    }
    if (password !== confirmation) {
      setError("Las contraseñas no coinciden.");
      return;
    }
    setError("");
    setSaving(true);
    try {
      setDone(await postRecovery("restablecer", { token, contrasena: password }));
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo actualizar la contraseña.");
    } finally {
      setSaving(false);
    }
  }

  if (!token) {
    return (
      <AccessCard
        title="Enlace incompleto"
        subtitle="Abre el enlace completo que te enviamos por correo."
      >
        <Link
          href="/recuperar"
          className="mt-10 block text-center font-bold text-brand-start underline-offset-2 hover:underline"
        >
          Solicitar un enlace nuevo
        </Link>
      </AccessCard>
    );
  }

  return (
    <AccessCard
      title="Crea tu nueva contraseña"
      subtitle="Usa al menos 8 caracteres, con letras y números."
    >
      {done ? (
        <div className="mt-10">
          <p role="status" className="rounded-control bg-brand-surface p-4 text-sm">
            {done}
          </p>
          <Link href="/login" className={submitClasses}>
            Iniciar sesión
          </Link>
        </div>
      ) : (
        <form onSubmit={submit} className="mt-10">
          <label htmlFor="reset-password" className="block font-bold">
            Nueva contraseña
          </label>
          <input
            id="reset-password"
            type="password"
            value={password}
            onChange={(event) => {
              setPassword(event.target.value);
              setError("");
            }}
            autoComplete="new-password"
            minLength={8}
            maxLength={72}
            required
            className={inputClasses}
          />
          <label htmlFor="reset-confirmation" className="mt-5 block font-bold">
            Repite la contraseña
          </label>
          <input
            id="reset-confirmation"
            type="password"
            value={confirmation}
            onChange={(event) => {
              setConfirmation(event.target.value);
              setError("");
            }}
            autoComplete="new-password"
            maxLength={72}
            required
            className={inputClasses}
          />
          {error && (
            <p role="alert" className="mt-3 text-caption text-brand-start">
              {error}
              {error.includes("expiró") && (
                <>
                  {" "}
                  <Link href="/recuperar" className="font-bold underline">
                    Pedir otro enlace
                  </Link>
                </>
              )}
            </p>
          )}
          <button type="submit" disabled={saving} className={submitClasses}>
            {saving ? "Guardando…" : "Guardar contraseña"}
          </button>
        </form>
      )}
    </AccessCard>
  );
}
