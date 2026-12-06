import type { Metadata } from "next";
import { TrainerClients } from "@/features/training/trainer-portal";

export const metadata: Metadata = { title: "Mis clientes · Entrenador | Imperium Cross" };

export default function TrainerClientsPage() {
  return <TrainerClients />;
}
