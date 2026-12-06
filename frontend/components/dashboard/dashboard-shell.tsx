"use client";

import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import type { KeyboardEvent, ReactNode } from "react";
import { demoProfiles } from "@/mocks/dashboard";
import { Dialog } from "@/components/ui/dialog";
import { useStaffPhoto } from "@/components/dashboard/use-staff-photo";
import {
  announceSessionChange,
  reloadForSession,
  useProtectedPage,
} from "@/features/access/session-sync";

type Profile = (typeof demoProfiles)[number];

function Sidebar({ profile, onNavigate }: { profile: Profile; onNavigate?: () => void }) {
  const pathname = usePathname();
  return (
    <>
      <Link
        href={profile.href}
        aria-label="Imperium Cross, volver al inicio del panel"
        onClick={onNavigate}
        className="mx-auto mt-5.25 block w-25"
      >
        <Image src="/landing/logo-footer.png" alt="Imperium Cross" width={100} height={100} />
      </Link>
      <nav
        aria-label={`Navegación de ${profile.label}`}
        className="mt-11.5 mr-5.25 ml-7 flex flex-col gap-5"
      >
        {profile.navigation.map((item) => {
          const content = (
            <>
              <span aria-hidden="true" className="shrink-0">
                ▣
              </span>
              <span className="whitespace-nowrap">{item.label}</span>
            </>
          );
          const base = "flex h-11 items-center gap-2.5 rounded-lg px-2.5 py-3.75 text-sm";

          return item.href ? (
            <Link
              key={item.label}
              href={item.href}
              aria-current={pathname === item.href ? "page" : undefined}
              onClick={onNavigate}
              className={`${base} ${pathname === item.href ? "bg-linear-to-r/srgb from-brand-start to-brand-end" : "hover:bg-white/10"} text-white`}
            >
              {content}
            </Link>
          ) : (
            <span
              key={item.label}
              aria-disabled="true"
              title="Disponible en una próxima entrega"
              className={`${base} cursor-default text-white/65`}
            >
              {content}
            </span>
          );
        })}
      </nav>
    </>
  );
}

type CurrentUser = { email: string; role: string; nombre: string | null };

// Sección del panel de cada rol (primer segmento de la URL) y su etiqueta en la cabecera.
const roleSections: Record<string, { section: string; label: string }> = {
  ROLE_ADMIN: { section: "admin", label: "Administrador" },
  ROLE_RECEPTION: { section: "recepcion", label: "Recepcionista" },
  ROLE_TRAINER: { section: "entrenador", label: "Entrenador" },
  ROLE_MEMBER: { section: "socio", label: "Socio" },
};

const profileSection = (profile: Profile) => profile.href.split("/")[1];

/** Usuario de la sesión según el backend; sin sesión válida vuelve al inicio de sesión. */
function useCurrentUser() {
  const [user, setUser] = useState<CurrentUser | null>(null);
  useEffect(() => {
    const controller = new AbortController();
    fetch("/api/auth/me", {
      signal: controller.signal,
      headers: { Accept: "application/json" },
      cache: "no-store",
    })
      .then(async (response) => {
        if (response.status === 401) {
          reloadForSession("/login");
          return;
        }
        if (response.ok) setUser((await response.json()) as CurrentUser);
      })
      .catch(() => {});
    return () => controller.abort();
  }, []);
  return user;
}

function initials(name: string) {
  return name
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase())
    .join("");
}

function ProfileMenu({ profile, user }: { profile: Profile; user: CurrentUser | null }) {
  const photo = useStaffPhoto();
  const name = user?.nombre ?? user?.email ?? "";
  const subtitle = user ? (roleSections[user.role]?.label ?? "") : "";
  const detailsRef = useRef<HTMLDetailsElement>(null);
  const [logoutError, setLogoutError] = useState("");

  function closeMenu() {
    if (detailsRef.current) detailsRef.current.open = false;
  }

  function closeOnEscape(event: KeyboardEvent<HTMLDetailsElement>) {
    if (event.key !== "Escape") return;
    event.preventDefault();
    closeMenu();
    detailsRef.current?.querySelector("summary")?.focus();
  }

  async function logout() {
    setLogoutError("");
    try {
      const response = await fetch("/api/auth/logout", { method: "POST" });
      if (!response.ok) {
        setLogoutError("No se pudo cerrar la sesión. Inténtalo nuevamente.");
        return;
      }
      // Las demás pestañas también salen, y se carga el login como página nueva (sin el estado
      // en memoria del panel) reemplazando la entrada actual del historial.
      announceSessionChange("logout");
      reloadForSession("/login");
    } catch {
      setLogoutError("No se pudo conectar para cerrar la sesión.");
    }
  }

  return (
    <details ref={detailsRef} onKeyDown={closeOnEscape} className="relative min-w-0">
      <summary
        aria-label={`Opciones de la cuenta de ${name}`}
        className="flex cursor-pointer list-none items-center gap-3.75 rounded-control [&::-webkit-details-marker]:hidden"
      >
        {photo ? (
          <Image
            src={photo}
            unoptimized
            alt=""
            width={50}
            height={50}
            className="size-12.5 shrink-0 rounded-full object-cover max-sm:size-10"
          />
        ) : (
          <span
            aria-hidden="true"
            className="flex size-12.5 shrink-0 items-center justify-center rounded-full bg-brand-surface
              font-bold text-brand-start max-sm:size-10"
          >
            {initials(name)}
          </span>
        )}
        <span className="min-w-0 text-sm">
          <span className="block truncate">{name}</span>
          <span className="block text-xs text-line">{subtitle}</span>
        </span>
        <span aria-hidden="true" className="rotate-90 text-line">
          ›
        </span>
      </summary>
      <nav
        aria-label="Opciones de cuenta"
        className="absolute top-full right-0 z-20 mt-3 w-60 max-w-[calc(100vw-32px)] rounded-media
          border border-line bg-white p-3 text-sm shadow-lg"
      >
        <p className="px-3 py-2 text-xs text-muted">Cuenta · {profile.label}</p>
        {logoutError && (
          <p role="alert" className="px-3 py-2 text-xs text-brand-start">
            {logoutError}
          </p>
        )}
        <button
          type="button"
          onClick={() => void logout()}
          className="mt-2 block w-full cursor-pointer border-t border-dashboard-line px-3 py-2.5 text-left text-brand-start"
        >
          Salir
        </button>
      </nav>
    </details>
  );
}

export function DashboardShell({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const user = useCurrentUser();
  useProtectedPage(user?.email ?? null);
  const profile =
    demoProfiles.find((item) => {
      const prefix = profileSection(item);
      return pathname === `/${prefix}` || pathname.startsWith(`/${prefix}/`);
    }) ?? demoProfiles[0];
  const [navigationOpen, setNavigationOpen] = useState(false);

  // Cada rol solo ve su sección: si abre otra (p. ej. un socio en /admin), vuelve a la suya.
  const ownSection = user ? roleSections[user.role]?.section : undefined;
  const wrongSection = Boolean(ownSection && profileSection(profile) !== ownSection);
  useEffect(() => {
    if (!wrongSection || !ownSection) return;
    const home = demoProfiles.find((item) => profileSection(item) === ownSection);
    router.replace(home?.navigation.find((item) => item.href)?.href ?? "/login");
  }, [wrongSection, ownSection, router]);

  useEffect(() => {
    const desktop = window.matchMedia("(min-width: 1024px)");
    function closeOnDesktop() {
      if (desktop.matches) setNavigationOpen(false);
    }
    desktop.addEventListener("change", closeOnDesktop);
    return () => desktop.removeEventListener("change", closeOnDesktop);
  }, []);

  return (
    <div className="min-h-dvh bg-dashboard-canvas lg:pl-sidebar">
      <a
        href="#dashboard-content"
        className="fixed top-2 left-2 z-50 -translate-y-[180%] bg-white p-3 focus:translate-y-0"
      >
        Saltar al contenido
      </a>
      <aside className="fixed inset-y-0 left-0 hidden w-sidebar overflow-y-auto bg-ink text-white lg:block">
        <Sidebar profile={profile} />
      </aside>
      <header
        data-ui="dashboard-header"
        className="flex h-dashboard-header items-center justify-end gap-14.5 bg-white px-[55px]
          max-lg:h-22 max-lg:justify-between max-lg:gap-4 max-lg:px-6 max-sm:px-4"
      >
        <button
          type="button"
          aria-label="Abrir navegación"
          aria-haspopup="dialog"
          aria-expanded={navigationOpen}
          onClick={() => setNavigationOpen(true)}
          className="flex size-11 shrink-0 cursor-pointer items-center justify-center rounded-control
            border border-dashboard-line text-2xl lg:hidden"
        >
          <span aria-hidden="true">☰</span>
        </button>
        <ProfileMenu profile={profile} user={user} />
      </header>
      <main
        id="dashboard-content"
        className="min-w-0 pt-[29px] pr-[52px] pb-12 pl-[53px] max-xl:px-8 max-lg:px-6 max-sm:px-4"
      >
        {wrongSection ? null : children}
      </main>
      <Dialog
        open={navigationOpen}
        onClose={() => setNavigationOpen(false)}
        labelledBy="navigation-title"
        drawer
      >
        <h2 id="navigation-title" data-dialog-heading tabIndex={-1} className="sr-only">
          Navegación de {profile.label}
        </h2>
        <Sidebar profile={profile} onNavigate={() => setNavigationOpen(false)} />
      </Dialog>
    </div>
  );
}
