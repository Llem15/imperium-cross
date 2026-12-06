/** Panel de cada rol: la sección (primer segmento de la URL) y su página de inicio. */
export const roleHomes: Record<string, { section: string; home: string }> = {
  ROLE_ADMIN: { section: "admin", home: "/admin" },
  ROLE_RECEPTION: { section: "recepcion", home: "/recepcion/clientes" },
  ROLE_TRAINER: { section: "entrenador", home: "/entrenador/clientes" },
  ROLE_MEMBER: { section: "socio", home: "/socio/mi-rutina" },
};

const internalSections = new Set(Object.values(roleHomes).map((item) => item.section));

/** Sección interna de una ruta (admin, recepcion, entrenador, socio) o null si es pública. */
export function internalSection(pathname: string) {
  const section = pathname.split("/")[1] ?? "";
  return internalSections.has(section) ? section : null;
}

/**
 * Adónde debe ir una petición según la sesión: null si puede seguir.
 * - Páginas internas sin sesión → inicio de sesión.
 * - Páginas internas de otro rol → la página de inicio del propio rol.
 * - Inicio de sesión con una sesión abierta → la página de inicio de esa sesión (para entrar
 *   con otra cuenta primero hay que salir; así no conviven dos cuentas en el mismo navegador).
 */
export function sessionRedirect(pathname: string, role: string | null) {
  const own = role ? roleHomes[role] : undefined;
  const section = internalSection(pathname);
  if (section) {
    if (!own) return "/login";
    return section === own.section ? null : own.home;
  }
  if (pathname === "/login" && own) return own.home;
  return null;
}
