"use client";

import { useEffect, useState } from "react";
import type { FormEvent } from "react";
import { plans } from "../landing-content";
import { getRegistrationOptions } from "./registration-data";
import {
  normalizeApprovalCode,
  planForSessions,
  removeSession,
  scheduledSessions,
  sessionsLabel,
  toggleSession,
  validateApplicant,
} from "./registration-model";
import type {
  Applicant,
  ApplicantErrors,
  PaymentMethod,
  PlanId,
  RegistrationOptions,
  Weekday,
  WeeklySchedule,
} from "./registration-model";
import type { PaymentResult } from "./registration-payment-model";
import { inscriptionErrorMessage, parseInscriptionResult } from "./registration-api";

export type RegistrationStep = 1 | 2 | 3 | 4;

export function useRegistration(initialPlanId: PlanId) {
  const [step, setStep] = useState<RegistrationStep>(1);
  const [data, setData] = useState<Applicant>({
    firstName: "",
    lastName: "",
    email: "",
    password: "",
    phone: "",
    dni: "",
    goal: "",
  });
  const [errors, setErrors] = useState<ApplicantErrors>({});
  const [schedule, setSchedule] = useState<WeeklySchedule>({});
  const [options, setOptions] = useState<RegistrationOptions | null>(null);
  const [optionsFailed, setOptionsFailed] = useState(false);
  const [optionsRequest, setOptionsRequest] = useState(0);
  const [planId, setPlanId] = useState<PlanId>(initialPlanId);
  const [planNotice, setPlanNotice] = useState<string | null>(null);
  const [method, setMethod] = useState<PaymentMethod>("card");
  const [approvalCode, setApprovalCode] = useState("");
  const [payment, setPayment] = useState<PaymentResult | null>(null);
  const [completed, setCompleted] = useState(false);
  const [registrationSubmitting, setRegistrationSubmitting] = useState(false);
  const [registrationError, setRegistrationError] = useState<string>();

  useEffect(() => {
    let active = true;

    getRegistrationOptions()
      .then((loaded) => {
        if (active) setOptions(loaded);
      })
      .catch(() => {
        if (active) setOptionsFailed(true);
      });

    return () => {
      active = false;
    };
  }, [optionsRequest]);

  function retryOptions() {
    setOptionsFailed(false);
    setOptionsRequest((current) => current + 1);
  }

  function updateField(name: keyof Applicant, value: string) {
    const clean =
      name === "firstName" || name === "lastName"
        ? value
            .replace(/[^\p{L} ]/gu, "")
            .replace(/ {2,}/g, " ")
            .trimStart()
            .slice(0, 30)
        : name === "phone"
          ? value.replace(/\D/g, "").slice(0, 9)
          : name === "dni"
            ? value.replace(/\D/g, "").slice(0, 8)
            : name === "password"
              ? value.slice(0, 64)
              : value;
    setData((current) => ({ ...current, [name]: clean }));
    setErrors((current) => ({ ...current, [name]: undefined }));
  }

  function nextStep(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const nextErrors = validateApplicant(data);
    const firstError = (Object.keys(nextErrors) as (keyof Applicant)[])[0];
    setErrors(nextErrors);

    if (firstError) {
      const control = event.currentTarget.elements.namedItem(firstError);
      if (control instanceof HTMLElement) control.focus();
      return;
    }

    setStep(2);
  }

  function toggleScheduleSession(day: Weekday, start: string) {
    setSchedule((current) => toggleSession(current, day, start));
  }

  function removeScheduleSession(day: Weekday) {
    setSchedule((current) => removeSession(current, day));
  }

  function confirmSchedule(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const count = scheduledSessions(schedule).length;
    if (!options || count === 0) return;

    const nextPlanId = planForSessions(planId, options.sessionsByPlan, count);
    const nextPlan = plans.find((plan) => plan.id === nextPlanId);
    setPlanNotice(
      nextPlanId !== planId && nextPlan
        ? `Cambiamos a ${nextPlan.name} porque elegiste ${sessionsLabel(count)}.`
        : null,
    );
    setPlanId(nextPlanId);
    setStep(3);
  }

  function selectPlan(nextPlanId: PlanId) {
    setPlanId(nextPlanId);
    setPlanNotice(null);
  }

  function updateApprovalCode(value: string) {
    setApprovalCode(normalizeApprovalCode(value));
    setRegistrationError(undefined);
  }

  async function submitRegistration() {
    if (registrationSubmitting) return;
    if (method !== "cash" && !/^\d{6}$/.test(approvalCode)) {
      setRegistrationError("Ingresa un código de aprobación de 6 dígitos.");
      return;
    }

    setRegistrationSubmitting(true);
    setRegistrationError(undefined);
    try {
      const methods = { card: "Tarjeta", yape: "Yape", cash: "Efectivo" } as const;
      const response = await fetch("/api/inscripciones", {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({
          nombres: data.firstName,
          apellidos: data.lastName,
          dni: data.dni,
          telefono: data.phone,
          correo: data.email,
          contrasena: data.password,
          objetivo: data.goal,
          plan: planId,
          metodoPago: methods[method],
          codigoAprobacion: method === "cash" ? "" : approvalCode,
          horarios: scheduledSessions(schedule).map((session) => ({
            diaSemana: session.day.id,
            horaInicio: `${session.start}:00`,
          })),
        }),
      });
      const payload: unknown = await response.json().catch(() => null);
      if (!response.ok) {
        throw new Error(inscriptionErrorMessage(payload, response.status));
      }

      const result = parseInscriptionResult(payload);
      setPayment({
        method,
        approvalCode: result.codigoAprobacion,
        status: result.estadoPago,
      });
      setCompleted(true);
    } catch (cause) {
      setRegistrationError(
        cause instanceof TypeError
          ? "No se pudo conectar con el servidor. No se creó la inscripción."
          : cause instanceof Error
            ? cause.message
            : "No se pudo registrar la inscripción. Inténtalo nuevamente.",
      );
    } finally {
      setRegistrationSubmitting(false);
    }
  }

  function continueRegistration(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (method === "cash") {
      void submitRegistration();
    } else {
      setStep(4);
    }
  }

  function goToStep(nextStep: RegistrationStep) {
    setStep(nextStep);
  }

  return {
    step,
    data,
    errors,
    schedule,
    options,
    optionsFailed,
    planId,
    planNotice,
    method,
    approvalCode,
    payment,
    completed,
    registrationSubmitting,
    registrationError,
    updateField,
    nextStep,
    retryOptions,
    toggleScheduleSession,
    removeScheduleSession,
    confirmSchedule,
    selectPlan,
    setMethod,
    updateApprovalCode,
    continueRegistration,
    submitRegistration,
    goToStep,
  };
}
