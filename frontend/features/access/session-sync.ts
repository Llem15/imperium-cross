"use client";

import { useEffect } from "react";

/**
 * Sincroniza la sesión entre pestañas del mismo navegador. Todas comparten la misma cookie, así
 * que cuando una entra o sale, las demás se recargan y el servidor (proxy.ts) decide qué mostrar:
 * el login si ya no hay sesión o el panel de la cuenta que quedó abierta.
 */
const channelName = "imperium-session";

type SessionEvent = "login" | "logout";

function hidePage() {
  document.documentElement.style.visibility = "hidden";
}

function showPage() {
  document.documentElement.style.visibility = "";
}

/** Recarga la ruta actual sin dejar una entrada nueva en el historial, con la página ya oculta. */
export function reloadForSession(path = window.location.pathname + window.location.search) {
  hidePage();
  window.location.replace(path);
}

/** Avisa a las otras pestañas que la sesión cambió en esta. */
export function announceSessionChange(event: SessionEvent) {
  if (typeof BroadcastChannel === "undefined") return;
  const channel = new BroadcastChannel(channelName);
  channel.postMessage(event);
  channel.close();
}

async function sessionEmail(): Promise<string | null> {
  try {
    const response = await fetch("/api/auth/me", {
      headers: { Accept: "application/json" },
      cache: "no-store",
    });
    if (!response.ok) return null;
    const user: unknown = await response.json();
    return typeof user === "object" &&
      user !== null &&
      "email" in user &&
      typeof user.email === "string"
      ? user.email
      : null;
  } catch {
    // Sin conexión no se puede comprobar: se trata como sesión no válida.
    return null;
  }
}

/**
 * Protege una página con sesión (paneles internos):
 * - Si otra pestaña entra o sale, esta se recarga.
 * - Al volver con «Atrás» (o desde otra pestaña), la página se oculta hasta comprobar que la
 *   misma cuenta sigue con sesión; si no, se va al login sin mostrar nada de lo anterior.
 */
export function useProtectedPage(expectedEmail: string | null) {
  useEffect(() => {
    const channel =
      typeof BroadcastChannel === "undefined" ? null : new BroadcastChannel(channelName);
    if (channel) channel.onmessage = () => reloadForSession();

    async function verify() {
      const email = await sessionEmail();
      if (!email) {
        reloadForSession("/login");
        return;
      }
      if (expectedEmail && email.toLowerCase() !== expectedEmail.toLowerCase()) {
        reloadForSession();
        return;
      }
      showPage();
    }

    // Antes de que el navegador guarde la página en su caché de «Atrás/Adelante», se oculta: así,
    // si se restaura después de cerrar sesión, no se ve ni un instante hasta comprobar la sesión.
    function onPageHide(event: PageTransitionEvent) {
      if (event.persisted) hidePage();
    }
    function onPageShow(event: PageTransitionEvent) {
      if (event.persisted) void verify();
    }
    function onVisible() {
      if (document.visibilityState === "visible") void verify();
    }

    window.addEventListener("pagehide", onPageHide);
    window.addEventListener("pageshow", onPageShow);
    document.addEventListener("visibilitychange", onVisible);
    return () => {
      channel?.close();
      window.removeEventListener("pagehide", onPageHide);
      window.removeEventListener("pageshow", onPageShow);
      document.removeEventListener("visibilitychange", onVisible);
    };
  }, [expectedEmail]);
}

/**
 * En el login: si otra pestaña inicia sesión, esta se recarga y el servidor la lleva al panel de
 * esa cuenta (no se puede abrir una segunda cuenta en paralelo). Si se restaura con «Atrás»
 * después de entrar, también se recarga para que el servidor decida.
 */
export function useLoginPageSync() {
  useEffect(() => {
    const channel =
      typeof BroadcastChannel === "undefined" ? null : new BroadcastChannel(channelName);
    if (channel) {
      channel.onmessage = (message: MessageEvent<SessionEvent>) => {
        if (message.data === "login") reloadForSession();
      };
    }
    function onPageShow(event: PageTransitionEvent) {
      if (event.persisted) reloadForSession();
    }
    window.addEventListener("pageshow", onPageShow);
    return () => {
      channel?.close();
      window.removeEventListener("pageshow", onPageShow);
    };
  }, []);
}
