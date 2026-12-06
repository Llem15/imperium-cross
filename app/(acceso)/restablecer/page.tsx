import type { Metadata } from "next";
import { Suspense } from "react";
import { PasswordReset } from "@/features/access/password-recovery";

export const metadata: Metadata = { title: "Nueva contraseña | Imperium Cross" };

// El token llega en la URL (?token=…); useSearchParams va dentro de Suspense.
export default function ResetPasswordPage() {
  return (
    <Suspense fallback={<main className="min-h-dvh" />}>
      <PasswordReset />
    </Suspense>
  );
}
