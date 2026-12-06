"use client";

import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import type { ReactNode } from "react";
import { StatusBadge } from "@/components/dashboard/dashboard-ui";
import {
  Button,
  DataTable,
  ManagementPanel,
  Notice,
  RecordForm,
  RowAction,
} from "@/components/dashboard/management-ui";
import { useStaffPhoto } from "@/components/dashboard/use-staff-photo";
import { apiBaseUrl } from "@/features/api/api-base-url";
import { apiRequest } from "@/features/api/api-request";
import { downloadReceipt } from "@/features/members/payment-receipt";
import {
  centsFrom,
  datePart,
  membershipBadge,
  paymentMethodFromSql,
  sessionRange,
  weekdayName,
} from "@/features/members/member-portal-model";
import type {
  MemberNote,
  MemberPaymentRow,
  MemberTrainer,
  MemberProfileData,
  MemberScheduleRow,
  RenewalResult,
} from "@/features/members/member-portal-model";
import { PaymentOptions } from "@/features/products/product-pages";
import { money, paymentLabels } from "@/mocks/internal-data";
import type { PaymentMethod } from "@/mocks/internal-data";

type Loaded<T> =
  { status: "loading" } | { status: "error"; message: string } | { status: "ready"; data: T };

/** Carga un recurso de /api/socio; `reload` lo vuelve a pedir. */
function useMemberResource<T>(path: string): [Loaded<T>, () => void] {
  const [state, setState] = useState<Loaded<T>>({ status: "loading" });
  const [version, setVersion] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    apiRequest<T>(path, { signal: controller.signal })
      .then((data) => setState({ status: "ready", data }))
      .catch((cause) => {
        if (controller.signal.aborted) return;
        setState({
          status: "error",
          message: cause instanceof Error ? cause.message : "No se pudo cargar la información.",
        });
      });
    return () => controller.abort();
  }, [path, version]);
  return [state, () => setVersion((current) => current + 1)];
}

function LoadState({ state }: { state: Loaded<unknown> }) {
  if (state.status === "loading")
    return (
      <p role="status" className="mt-10 text-sm text-muted">
        Cargando…
      </p>
    );
  if (state.status === "error")
    return (
      <p role="alert" className="mt-10 text-sm text-brand-start">
        {state.message}
      </p>
    );
  return null;
}

function ProfileCard({ title, children }: { title: string; children: ReactNode }) {
  return (
    <section className="min-w-0 rounded-media border border-line p-5">
      <h2 className="mb-5">{title}</h2>
      {children}
    </section>
  );
}

function Row({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="flex justify-between gap-5">
      <dt className="text-muted">{label}</dt>
      <dd>{children}</dd>
    </div>
  );
}

/** Horarios semanales reservados (dbo.ReservaEntrenamiento) con su próxima sesión. */
function MemberScheduleList({ state }: { state: Loaded<MemberScheduleRow[]> }) {
  if (state.status === "loading") return <p className="text-sm text-muted">Cargando…</p>;
  if (state.status === "error") return <p className="text-sm text-brand-start">{state.message}</p>;
  if (!state.data.length)
    return (
      <p className="text-sm text-muted">
        Aún no tienes horarios reservados. Pídelos en el gimnasio.
      </p>
    );
  return (
    <ul className="space-y-3 text-sm">
      {state.data.map((item) => (
        <li
          key={item.idReserva}
          className="rounded-control border border-status-info bg-status-info-surface p-3"
        >
          <p className="flex justify-between gap-3">
            <strong>{weekdayName(item.diaSemana)}</strong>
            <span>{sessionRange(item.horaInicio)}</span>
          </p>
          <p className="mt-1 text-xs text-muted">
            Con {item.entrenador} · próxima sesión {item.proximaSesion ?? "—"} ·{" "}
            {item.sesionesPendientes} por delante
          </p>
        </li>
      ))}
    </ul>
  );
}

function initials(name: string) {
  return name
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase())
    .join("");
}

/** "2026-11-21" → "21/11/2026". */
function dayText(date: string) {
  const [year, month, day] = date.slice(0, 10).split("-");
  return `${day}/${month}/${year}`;
}

/** Entrenador asignado: quién es, qué rutina te dio y cómo contactarlo. */
/** Foto del entrenador asignado (/api/socio/entrenador/foto); sus iniciales si no tiene. */
function TrainerAvatar({ name }: { name: string }) {
  const [photo, setPhoto] = useState<string | null>(null);
  useEffect(() => {
    const controller = new AbortController();
    let objectUrl: string | null = null;
    fetch(`${apiBaseUrl}/api/socio/entrenador/foto`, {
      signal: controller.signal,
      cache: "no-store",
    })
      .then(async (response) => {
        if (!response.ok || response.status === 204) return;
        objectUrl = URL.createObjectURL(await response.blob());
        setPhoto(objectUrl);
      })
      .catch(() => {});
    return () => {
      controller.abort();
      if (objectUrl) URL.revokeObjectURL(objectUrl);
    };
  }, []);
  if (photo)
    return (
      <Image
        src={photo}
        unoptimized
        alt={`Foto de ${name}`}
        width={56}
        height={56}
        className="size-14 shrink-0 rounded-full object-cover"
      />
    );
  return (
    <span
      aria-hidden="true"
      className="flex size-14 shrink-0 items-center justify-center rounded-full bg-brand-surface font-bold text-brand-start"
    >
      {initials(name)}
    </span>
  );
}

function TrainerCard({ trainer }: { trainer: MemberTrainer | null }) {
  if (!trainer)
    return (
      <p className="text-sm text-muted">
        Aún no tienes entrenador asignado. Se asigna junto con tu rutina según tu objetivo.
      </p>
    );
  return (
    <div className="text-sm">
      <div className="flex items-center gap-4">
        <TrainerAvatar name={trainer.nombre} />
        <div className="min-w-0">
          <p className="font-semibold">{trainer.nombre}</p>
          <p className="text-xs text-muted">Te acompaña desde el {dayText(trainer.desde)}</p>
        </div>
      </div>
      <dl className="mt-5 space-y-4">
        <Row label="Rutina">{trainer.rutina}</Row>
        <Row label="Correo">
          <a
            href={`mailto:${trainer.correo}`}
            className="break-all text-status-info underline-offset-2 hover:underline"
          >
            {trainer.correo}
          </a>
        </Row>
        <Row label="Teléfono">
          {trainer.telefono ? (
            <a
              href={`tel:+51${trainer.telefono}`}
              className="text-status-info underline-offset-2 hover:underline"
            >
              {trainer.telefono}
            </a>
          ) : (
            "—"
          )}
        </Row>
      </dl>
    </div>
  );
}

/** Notas de seguimiento del entrenador (dbo.NotaSeguimiento), las más recientes primero. */
function TrainerNotes({ state }: { state: Loaded<MemberNote[]> }) {
  const [showAll, setShowAll] = useState(false);
  let content: ReactNode;
  if (state.status === "loading") content = <p className="text-sm text-muted">Cargando…</p>;
  else if (state.status === "error")
    content = <p className="text-sm text-brand-start">{state.message}</p>;
  else if (!state.data.length)
    content = (
      <p className="text-sm text-muted">
        Tu entrenador todavía no ha dejado notas. Aquí verás sus comentarios sobre tu avance.
      </p>
    );
  else {
    const notes = showAll ? state.data : state.data.slice(0, 3);
    content = (
      <>
        <ul className="space-y-3">
          {notes.map((note) => (
            <li key={note.idNota} className="rounded-control border border-line p-4 text-sm">
              <p className="text-xs text-muted">
                {dayText(note.fecha)} · {note.entrenador}
              </p>
              <p className="mt-2 whitespace-pre-wrap">{note.nota}</p>
            </li>
          ))}
        </ul>
        {state.data.length > 3 && (
          <button
            type="button"
            onClick={() => setShowAll(!showAll)}
            className="mt-3 cursor-pointer text-sm text-brand-start underline-offset-2 hover:underline"
          >
            {showAll ? "Ver menos" : `Ver todas (${state.data.length})`}
          </button>
        )}
      </>
    );
  }
  return (
    <section
      aria-labelledby="trainer-notes-title"
      className="mt-5 rounded-media border border-line p-5"
    >
      <h2 id="trainer-notes-title">Notas de tu entrenador</h2>
      <p className="mt-2 mb-5 text-sm text-line">Comentarios sobre tu avance y recomendaciones</p>
      {content}
    </section>
  );
}

export function MemberProfile() {
  const [state] = useMemberResource<MemberProfileData>("/api/socio/perfil");
  const [payments] = useMemberResource<MemberPaymentRow[]>("/api/socio/pagos");
  const [schedule] = useMemberResource<MemberScheduleRow[]>("/api/socio/horarios");
  const [notes] = useMemberResource<MemberNote[]>("/api/socio/notas");
  const photo = useStaffPhoto();

  if (state.status !== "ready")
    return (
      <ManagementPanel title="Mi perfil">
        <LoadState state={state} />
      </ManagementPanel>
    );

  const member = state.data;
  const membership = member.membresia;
  const badge = membershipBadge(membership?.estado);
  const lastPayment = payments.status === "ready" ? payments.data[0] : undefined;

  return (
    <ManagementPanel
      title="Mi perfil"
      subtitle="Visualización de mis datos, membresía y asistencia"
    >
      <div className="mt-10 flex items-center gap-10 max-sm:flex-col max-sm:items-start">
        {photo && (
          <Image
            src={photo}
            alt=""
            width={100}
            height={100}
            unoptimized
            className="size-25 rounded-full object-cover"
          />
        )}
        <div>
          <h2>
            {member.nombres} {member.apellidos}
          </h2>
          <p className="mt-3 break-all text-line">{member.correo}</p>
          <p className="mt-3 text-line">{member.telefono ?? "—"}</p>
        </div>
      </div>
      <div className="mt-10 grid grid-cols-2 gap-5 max-md:grid-cols-1">
        <ProfileCard title="Mis datos">
          <dl className="space-y-5 text-sm">
            <Row label="Objetivo">{member.objetivo ?? "—"}</Row>
            <Row label="Fecha de registro">{member.fechaRegistro}</Row>
            <Row label="DNI">{member.dni}</Row>
          </dl>
        </ProfileCard>
        <ProfileCard title="Membresía">
          <dl className="space-y-5 text-sm">
            <Row label="Plan">{membership?.nombrePlan ?? "—"}</Row>
            <Row label="Estado de membresía">
              <StatusBadge status={badge.status} label={badge.label} />
            </Row>
            <Row label="Fecha de inicio">{membership?.fechaInicio ?? "—"}</Row>
            <Row label="Vencimiento">{membership?.fechaFin ?? "—"}</Row>
          </dl>
        </ProfileCard>
        <ProfileCard title="Entrenador">
          <TrainerCard trainer={member.entrenador} />
        </ProfileCard>
        <ProfileCard title="Mis horarios">
          <MemberScheduleList state={schedule} />
        </ProfileCard>
        <ProfileCard title="Asistencia">
          <p className="flex justify-between text-sm">
            <span className="text-muted">Código</span>
            <strong className="text-status-success">#{member.idCliente}</strong>
          </p>
          <dl className="mt-4 grid grid-cols-3 gap-3 text-center text-sm">
            {[
              { label: "Este mes", value: member.asistenciasMes },
              { label: "Total", value: member.asistenciasTotal },
              { label: "Última visita", value: member.ultimaAsistencia?.slice(5) ?? "—" },
            ].map((item) => (
              <div
                key={item.label}
                className="rounded-control border border-status-info bg-status-info-surface p-2"
              >
                <dd className="text-status-info">{item.value}</dd>
                <dt className="mt-2 text-xs text-muted">{item.label}</dt>
              </div>
            ))}
          </dl>
        </ProfileCard>
      </div>
      <TrainerNotes state={notes} />
      <section className="mt-5 rounded-media border border-line p-5">
        <h2>Pagos y renovación</h2>
        <p className="mt-2 text-sm text-line">Información de tu membresía y pagos</p>
        <div className="mt-6 flex flex-wrap items-center justify-between gap-6 text-sm">
          <div>
            Último registro: {datePart(lastPayment?.fechaPago)}
            <p className="mt-2 text-muted">Próximo vencimiento: {membership?.fechaFin ?? "—"}</p>
          </div>
          <div className="flex flex-wrap gap-3">
            <Link
              href="/socio/pagos"
              className="rounded-media bg-brand-start p-3 font-bold text-white"
            >
              Pagar renovación
            </Link>
            <Link
              href="/socio/pagos#historial"
              className="rounded-media border border-brand-end p-3 font-bold text-brand-end"
            >
              Ver historial de pagos
            </Link>
          </div>
        </div>
      </section>
    </ManagementPanel>
  );
}

export function MemberPayments() {
  const [profile, reloadProfile] = useMemberResource<MemberProfileData>("/api/socio/perfil");
  const [payments, reloadPayments] = useMemberResource<MemberPaymentRow[]>("/api/socio/pagos");
  const [method, setMethod] = useState<PaymentMethod>("card");
  const [open, setOpen] = useState(false);
  const [receiptError, setReceiptError] = useState(false);
  const [renewed, setRenewed] = useState<RenewalResult | null>(null);

  const member = profile.status === "ready" ? profile.data : null;
  const plan = member?.membresia ?? null;
  const memberName = member ? `${member.nombres} ${member.apellidos}` : "Socio";
  const rows =
    payments.status === "ready"
      ? payments.data.map((row) => ({ ...row, id: String(row.idPago) }))
      : [];

  async function renew(code: string) {
    try {
      const result = await apiRequest<RenewalResult>("/api/socio/renovacion", {
        method: "POST",
        body: JSON.stringify({ metodoPago: paymentLabels[method], codigoAprobacion: code }),
      });
      setRenewed(result);
      setOpen(false);
      reloadProfile();
      reloadPayments();
    } catch (cause) {
      return cause instanceof Error ? cause.message : "No se pudo registrar la renovación.";
    }
  }

  return (
    <>
      <ManagementPanel title="Pagos" subtitle="Paga tu membresía y consulta tu historial">
        {profile.status !== "ready" && <LoadState state={profile} />}
        {renewed && (
          <Notice>
            Renovación pagada con el código {renewed.codigoAprobacion}. Vigencia del{" "}
            {renewed.fechaInicio} al {renewed.fechaFin}.
          </Notice>
        )}
        <PaymentOptions value={method} onChange={setMethod} cash={false} cards />
        <p className="my-5 rounded-control bg-brand-surface p-4 text-sm">
          <strong className="text-status-pending">¿Prefieres pagar en efectivo?</strong> Acércate a
          Recepción.
        </p>
        <div className="flex flex-wrap items-center justify-between gap-5 rounded-media border border-line p-5">
          <div>
            <h2>Monto a pagar</h2>
            <p className="mt-3 text-2xl font-bold">{plan ? money(centsFrom(plan.precio)) : "—"}</p>
            <p className="mt-2 text-sm text-muted">
              Renovación de membresía {plan?.nombrePlan ?? "sin plan"} ({plan?.duracionDias ?? 0}{" "}
              días)
            </p>
            {plan && !plan.planActivo && (
              <p className="mt-2 text-sm text-brand-start">
                Este plan ya no está disponible. Elige otro plan en recepción.
              </p>
            )}
          </div>
          <Button disabled={!plan?.planActivo} onClick={() => setOpen(true)}>
            Pagar ahora
          </Button>
        </div>
        <details id="historial" open className="mt-10 rounded-media border border-line p-5">
          <summary className="cursor-pointer">Historial de pagos</summary>
          <p className="mt-2 text-sm text-line">Consulta el historial y descarga comprobantes.</p>
          {payments.status !== "ready" && <LoadState state={payments} />}
          {receiptError && <Notice>No se pudo generar el comprobante. Inténtalo de nuevo.</Notice>}
          <DataTable
            rows={rows}
            caption="Historial de pagos"
            minWidth={650}
            columns={[
              { label: "Fecha", render: (row) => datePart(row.fechaPago) },
              { label: "Plan", render: (row) => row.nombrePlan },
              { label: "Monto", render: (row) => money(centsFrom(row.monto)) },
              { label: "Método", render: (row) => row.metodoPago },
              {
                label: "Estado",
                render: (row) => (
                  <StatusBadge
                    status={row.estadoPago === "Pagado" ? "active" : "pending"}
                    label={row.estadoPago}
                  />
                ),
              },
              {
                label: "Comprobante",
                render: (row) => (
                  <RowAction
                    kind="download"
                    label={`Descargar comprobante del ${datePart(row.fechaPago)}`}
                    disabled={row.estadoPago !== "Pagado"}
                    onClick={() => {
                      setReceiptError(false);
                      downloadReceipt(
                        {
                          id: `P-${String(row.idPago).padStart(6, "0")}`,
                          memberId: String(member?.idCliente ?? ""),
                          planId: row.nombrePlan,
                          cents: centsFrom(row.monto),
                          method: paymentMethodFromSql(row.metodoPago),
                          status: "paid",
                          date: datePart(row.fechaPago),
                        },
                        memberName,
                        row.nombrePlan,
                      ).catch(() => setReceiptError(true));
                    }}
                  />
                ),
              },
            ]}
          />
        </details>
      </ManagementPanel>
      {open && plan && (
        <RecordForm
          title="Pagar renovación"
          subtitle={`${plan.nombrePlan} · ${money(centsFrom(plan.precio))} · ${paymentLabels[method]}`}
          fields={[
            {
              name: "codigo",
              label: `Código de aprobación de ${paymentLabels[method]} (6 dígitos)`,
              pattern: "[0-9]{6}",
              maxLength: 6,
              minLength: 6,
              allowed: "digits",
              wide: true,
              autoComplete: "off",
            },
          ]}
          initialValues={{ codigo: "" }}
          submitLabel="Confirmar pago"
          onClose={() => setOpen(false)}
          onSubmit={(values) => renew(values.codigo)}
        />
      )}
    </>
  );
}
