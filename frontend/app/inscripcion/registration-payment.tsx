"use client";

import { plans } from "../landing-content";
import { primaryActionClasses } from "../ui-styles";
import { membershipDays, scheduledSessions } from "./registration-model";
import type { PaymentMethod, PlanId, WeeklySchedule } from "./registration-model";
import {
  actionsClasses,
  buttonClasses,
  fieldsClasses,
  formClasses,
  linkButtonClasses,
  secondaryButtonClasses,
  wideButtonClasses,
} from "./registration-styles";

type OnlinePaymentMethod = Exclude<PaymentMethod, "cash">;
const methodLabels: Record<OnlinePaymentMethod, string> = { card: "Tarjeta", yape: "Yape" };
const qrSize = 25;

function isDarkQrModule(row: number, column: number) {
  for (const [top, left] of [
    [0, 0],
    [0, qrSize - 7],
    [qrSize - 7, 0],
  ]) {
    const relativeRow = row - top;
    const relativeColumn = column - left;
    if (relativeRow < 0 || relativeRow > 6 || relativeColumn < 0 || relativeColumn > 6) {
      continue;
    }

    return (
      relativeRow === 0 ||
      relativeRow === 6 ||
      relativeColumn === 0 ||
      relativeColumn === 6 ||
      (relativeRow >= 2 && relativeRow <= 4 && relativeColumn >= 2 && relativeColumn <= 4)
    );
  }

  return (row * row + column * column + row * column * 3 + row * 7 + column * 11) % 7 < 3;
}

function DecorativeQrCode() {
  return (
    <svg
      role="img"
      aria-label="Código QR"
      viewBox={`0 0 ${qrSize} ${qrSize}`}
      shapeRendering="crispEdges"
      className="size-44 rounded-control border border-line bg-white p-2"
    >
      <rect width={qrSize} height={qrSize} fill="white" />
      {Array.from({ length: qrSize * qrSize }, (_, index) => {
        const row = Math.floor(index / qrSize);
        const column = index % qrSize;
        if (!isDarkQrModule(row, column)) return null;
        return <rect key={index} x={column} y={row} width="1" height="1" fill="#171717" />;
      })}
    </svg>
  );
}

type PaymentStepProps = {
  planId: PlanId;
  method: OnlinePaymentMethod;
  schedule: WeeklySchedule;
  approvalCode: string;
  onApprovalCodeChange: (value: string) => void;
  onChangeMethod: () => void;
  onBack: () => void;
  onSubmit: () => void;
  submitting: boolean;
  error?: string;
};

export function PaymentStep({
  planId,
  method,
  schedule,
  approvalCode,
  onApprovalCodeChange,
  onChangeMethod,
  onBack,
  onSubmit,
  submitting,
  error,
}: PaymentStepProps) {
  const plan = plans.find((item) => item.id === planId);
  const sessions = scheduledSessions(schedule);

  if (!plan) return null;

  return (
    <form
      data-ui="registration-form"
      className={formClasses}
      onSubmit={(event) => {
        event.preventDefault();
        onSubmit();
      }}
    >
      <div data-ui="registration-fields" className={fieldsClasses}>
        <div
          data-ui="payment-summary"
          className="flex flex-col gap-2 rounded-control bg-brand-surface px-3.75 py-2.5 text-sm"
        >
          <div className="flex min-w-0 flex-col gap-0.5">
            <strong>Plan {plan.name}</strong>
            <span className="text-xs text-muted">
              {[
                `${membershipDays} días`,
                ...sessions.map(({ day, start }) => `${day.short} ${start}`),
              ].join(" · ")}
            </span>
          </div>
          <div className="flex items-center justify-between gap-2.5 border-t border-line pt-2">
            <span className="text-muted">Total a pagar</span>
            <strong className="text-base text-brand-start">S/ {plan.price}</strong>
          </div>
        </div>
        <div className="flex items-center justify-between gap-2.5 text-sm">
          <span>
            Método seleccionado: <strong>{methodLabels[method]}</strong>
          </span>
          <button
            type="button"
            className={linkButtonClasses}
            onClick={onChangeMethod}
            disabled={submitting}
          >
            Cambiar
          </button>
        </div>
        {method === "yape" && (
          <div className="flex flex-col items-center gap-2 rounded-control border border-line p-3.75">
            <strong className="text-sm">Escanea el código QR</strong>
            <DecorativeQrCode />
          </div>
        )}
        <div className="flex flex-col gap-2.5">
          <label htmlFor="approvalCode" className="text-sm font-bold">
            Código de aprobación
          </label>
          <input
            id="approvalCode"
            name="approvalCode"
            type="text"
            inputMode="numeric"
            autoComplete="one-time-code"
            pattern="[0-9]{6}"
            maxLength={6}
            required
            value={approvalCode}
            onChange={(event) => onApprovalCodeChange(event.target.value)}
            aria-describedby="approval-code-hint"
            className="min-h-control w-full rounded-control border border-muted bg-white px-3.75
              py-2.5 text-center text-lg tracking-[0.3em] placeholder:text-muted"
            placeholder="000000"
          />
          <p id="approval-code-hint" className="text-xs text-muted">
            Ingresa los 6 dígitos del código.
          </p>
        </div>
        {error && (
          <p
            role="alert"
            className="rounded-control border border-brand-start bg-brand-surface px-3.75 py-2
              text-caption text-brand-start"
          >
            {error}
          </p>
        )}
      </div>
      <div data-ui="registration-actions" className={`${actionsClasses} justify-between`}>
        <button
          data-ui="registration-back"
          className={`${buttonClasses} ${secondaryButtonClasses}`}
          type="button"
          onClick={onBack}
          disabled={submitting}
        >
          Atrás
        </button>
        <button
          className={`${wideButtonClasses} ${primaryActionClasses}`}
          type="submit"
          disabled={submitting}
          aria-busy={submitting}
        >
          {submitting ? "Confirmando…" : "Confirmar pago"}
        </button>
      </div>
    </form>
  );
}
