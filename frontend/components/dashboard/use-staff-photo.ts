"use client";

import { useEffect, useState } from "react";
import { apiBaseUrl } from "@/features/api/api-base-url";

export const STAFF_PHOTO_EVENT = "staff-photo-updated";

/**
 * Foto del usuario que inició sesión (cualquier rol). El backend la busca por la sesión,
 * así que no depende del nombre ni del permiso para listar usuarios. Devuelve null si no tiene.
 */
export function useStaffPhoto(): string | null {
  const [photo, setPhoto] = useState<string | null>(null);
  const [tick, setTick] = useState(0);

  useEffect(() => {
    const refresh = () => setTick((current) => current + 1);
    window.addEventListener(STAFF_PHOTO_EVENT, refresh);
    return () => window.removeEventListener(STAFF_PHOTO_EVENT, refresh);
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    let objectUrl: string | null = null;
    async function load() {
      try {
        const response = await fetch(`${apiBaseUrl}/api/auth/me/foto`, {
          signal: controller.signal,
          cache: "no-store",
        });
        if (!response.ok || response.status === 204) {
          setPhoto(null);
          return;
        }
        objectUrl = URL.createObjectURL(await response.blob());
        setPhoto(objectUrl);
      } catch {}
    }
    void load();
    return () => {
      controller.abort();
      if (objectUrl) URL.revokeObjectURL(objectUrl);
    };
  }, [tick]);

  return photo;
}
