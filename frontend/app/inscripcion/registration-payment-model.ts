import type { PaymentMethod } from "./registration-model";

export type PaymentResult = {
  method: PaymentMethod;
  approvalCode: string | null;
  status: "Pagado" | "Pendiente";
};

export function priceToCents(price: string) {
  return Math.round(Number(price) * 100);
}
