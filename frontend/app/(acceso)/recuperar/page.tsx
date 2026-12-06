import type { Metadata } from "next";
import { PasswordRecoveryRequest } from "@/features/access/password-recovery";

export const metadata: Metadata = { title: "Recuperar contraseña | Imperium Cross" };

export default function RecoverPasswordPage() {
  return <PasswordRecoveryRequest />;
}
