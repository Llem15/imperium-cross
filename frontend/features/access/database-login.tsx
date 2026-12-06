"use client";

import Image from "next/image";
import Link from "next/link";
import { useRef, useState } from "react";
import type { FormEvent } from "react";
import { roleHomes } from "@/features/api/session-routes";
import { resolveLoginEmail } from "./login-account-aliases";
import { announceSessionChange, reloadForSession, useLoginPageSync } from "./session-sync";

export function DatabaseLogin() {
  useLoginPageSync();
  const usernameRef = useRef<HTMLInputElement>(null);
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState("");
  // Los campos empiezan como solo lectura para que el navegador no los rellene solo al abrir la
  // página con una contraseña guardada; se habilitan en cuanto la persona entra a cualquiera.
  const [editable, setEditable] = useState(false);
  const enableFields = () => setEditable(true);

  const [submitting, setSubmitting] = useState(false);

  async function submitLogin(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setSubmitting(true);
    try {
      const response = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({ email: resolveLoginEmail(username), password }),
      });
      const payload: unknown = await response.json();
      if (!response.ok) {
        const message =
          typeof payload === "object" &&
          payload !== null &&
          "error" in payload &&
          typeof payload.error === "string"
            ? payload.error
            : "No se pudo iniciar sesión.";
        setError(message);
        usernameRef.current?.focus();
        return;
      }

      let role: unknown = null;
      if (
        typeof payload === "object" &&
        payload !== null &&
        "user" in payload &&
        typeof payload.user === "object" &&
        payload.user !== null &&
        "role" in payload.user
      ) {
        role = payload.user.role;
      }
      const destination = typeof role === "string" ? roleHomes[role]?.home : undefined;
      if (!destination) {
        setError("La cuenta no tiene un perfil habilitado.");
        return;
      }
      // Carga completa (no navegación interna) y reemplazando el login en el historial: «Atrás»
      // no vuelve al formulario y las otras pestañas abiertas pasan a esta misma cuenta.
      announceSessionChange("login");
      reloadForSession(destination);
    } catch {
      setError("No se pudo conectar con el servidor. Inténtalo nuevamente.");
    } finally {
      setSubmitting(false);
    }
  }

  const inputClasses =
    "mt-2.5 min-h-10 w-full rounded-control border border-muted bg-white px-3.75 py-2.5 text-sm focus:outline-2 focus:outline-brand-start";

  return (
    <main className="grid min-h-dvh place-items-center px-4 py-12">
      <div className="w-full max-w-[441px]">
        <section
          aria-labelledby="login-title"
          className="rounded-media border border-line bg-white p-15 max-sm:px-6 max-sm:py-10"
        >
          <Image
            src="/landing/logo-header.png"
            alt="Imperium Cross"
            width={120}
            height={120}
            className="mx-auto"
            preload
          />
          <h1 id="login-title" className="text-center text-2xl font-bold">
            Imperium Cross
          </h1>
          <p className="mt-2.5 text-center text-sm text-muted">Bienvenido(a)</p>
          <form onSubmit={submitLogin} className="mt-11.25">
            <label htmlFor="login-username" className="block font-bold">
              Correo o usuario
            </label>
            <input
              id="login-username"
              ref={usernameRef}
              value={username}
              onChange={(event) => {
                setUsername(event.target.value);
                setError("");
              }}
              placeholder="correo@example.com"
              readOnly={!editable}
              onFocus={enableFields}
              autoComplete="username"
              autoCapitalize="none"
              spellCheck={false}
              required
              aria-invalid={Boolean(error)}
              aria-describedby={error ? "login-error" : undefined}
              className={inputClasses}
            />
            <label htmlFor="login-password" className="mt-5 block font-bold">
              Contraseña
            </label>
            <div className="relative">
              <input
                id="login-password"
                type={showPassword ? "text" : "password"}
                value={password}
                onChange={(event) => {
                  setPassword(event.target.value);
                  setError("");
                }}
                readOnly={!editable}
                onFocus={enableFields}
                autoComplete="current-password"
                placeholder="Contraseña"
                required
                className={`${inputClasses} pr-12`}
              />
              <button
                type="button"
                aria-label={showPassword ? "Ocultar contraseña" : "Mostrar contraseña"}
                aria-pressed={showPassword}
                onClick={() => setShowPassword(!showPassword)}
                className="absolute top-4 right-2 flex size-8 cursor-pointer items-center justify-center rounded-control"
              >
                <Image src="/dashboard/password-hidden.svg" alt="" width={20} height={20} />
              </button>
            </div>
            <Link
              href="/recuperar"
              className="mt-3 block text-right text-sm text-brand-start underline-offset-2 hover:underline"
            >
              ¿Olvidaste tu contraseña?
            </Link>
            {error && (
              <p id="login-error" role="alert" className="mt-3 text-caption text-brand-start">
                {error}
              </p>
            )}
            <button
              type="submit"
              disabled={submitting}
              className="mt-10 flex min-h-11.25 w-full cursor-pointer items-center justify-center rounded-media bg-linear-to-r/srgb from-brand-start to-brand-end p-2.5 font-bold text-white hover:brightness-95"
            >
              {submitting ? "Verificando…" : "Iniciar sesión"}
            </button>
          </form>
        </section>
      </div>
    </main>
  );
}
