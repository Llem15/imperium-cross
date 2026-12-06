import type { Metadata } from "next";
import { TrainerTracking } from "@/features/training/trainer-portal";

export const metadata: Metadata = { title: "Seguimiento | Imperium Cross" };

export default function Page() {
  return <TrainerTracking />;
}
