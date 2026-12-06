export type InscriptionResult = {
  idPago: number;
  codigoAprobacion: string | null;
  estadoPago: "Pagado" | "Pendiente";
};

export function parseInscriptionResult(value: unknown): InscriptionResult {
  if (typeof value !== "object" || value === null) {
    throw new Error("La respuesta de inscripción no tiene el formato esperado.");
  }

  const result = value as Record<string, unknown>;
  const idPago = result.idPago;
  const codigoAprobacion =
    typeof result.codigoAprobacion === "string" ? result.codigoAprobacion : null;
  const estadoPago = result.estadoPago;
  const paidWithApprovalCode =
    estadoPago === "Pagado" && codigoAprobacion !== null && /^\d{6}$/.test(codigoAprobacion);
  const pendingCashPayment = estadoPago === "Pendiente" && result.codigoAprobacion === null;
  if (
    typeof idPago !== "number" ||
    !Number.isInteger(idPago) ||
    !(paidWithApprovalCode || pendingCashPayment)
  ) {
    throw new Error("La respuesta de inscripción no tiene el formato esperado.");
  }

  return {
    idPago,
    codigoAprobacion: paidWithApprovalCode ? codigoAprobacion : null,
    estadoPago: paidWithApprovalCode ? "Pagado" : "Pendiente",
  };
}

export function inscriptionErrorMessage(value: unknown, status: number) {
  if (typeof value === "object" && value !== null) {
    const body = value as Record<string, unknown>;
    for (const key of ["detail", "message", "error"]) {
      const message = body[key];
      if (typeof message === "string" && message.trim()) return message;
    }
  }

  return `No se pudo completar la inscripción (HTTP ${status}).`;
}
