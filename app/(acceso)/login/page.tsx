import type { Metadata } from "next";
import { DatabaseLogin } from "@/features/access/database-login";

export const metadata: Metadata = { title: "Acceso | Imperium Cross" };

export default function LoginPage() {
  return <DatabaseLogin />;
}
