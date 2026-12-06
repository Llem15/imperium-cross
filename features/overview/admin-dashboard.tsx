"use client";

import { apiBaseUrl } from "@/features/api/api-base-url";
import Image from "next/image";
import { useEffect, useState } from "react";
import { Button } from "@/components/dashboard/management-ui";
import {
  activeClientsOn,
  addDays,
  endingBetween,
  incomeBars,
  lastDay,
  monthName,
} from "./dashboard-model";
import type { DashboardMembership, MonthBar, MonthlyIncome } from "./dashboard-model";

type MonthDetail = {
  anio: number;
  mes: number;
  ingresosMatriculas: number;
  ingresosVentas: number;
  pagos: number;
  ventas: number;
  nuevosClientes: number;
  nuevasMembresias: number;
  asistencias: number;
  metodosPago: { metodo: string; cantidad: number; total: number }[];
};
type Summary = {
  ingresosMensuales: MonthlyIncome[];
  actividad: { titulo: string; detalle: string; fecha: string }[];
  detalle: MonthDetail | null;
};
type Metric = { label: string; value: string; detail: string; negative?: boolean };

function formatMoney(amount: number) {
  return `S/ ${new Intl.NumberFormat("es-PE", { maximumFractionDigits: 2 }).format(amount)}`;
}

function localDate(date: Date) {
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${date.getFullYear()}-${month}-${day}`;
}

function relativeTime(iso: string) {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "";
  if (iso.length <= 10 || /T00:00/.test(iso)) {
    const days = Math.round(
      (Date.parse(localDate(new Date())) - Date.parse(localDate(date))) / 86400000,
    );
    if (days <= 0) return "Hoy";
    if (days === 1) return "Ayer";
    if (days < 30) return `Hace ${days} días`;
  } else {
    const minutes = Math.floor((Date.now() - date.getTime()) / 60000);
    if (minutes < 1) return "Ahora";
    if (minutes < 60) return `Hace ${minutes} min`;
    const hours = Math.floor(minutes / 60);
    if (hours < 24) return `Hace ${hours} h`;
    const days = Math.floor(hours / 24);
    if (days === 1) return "Ayer";
    if (days < 30) return `Hace ${days} días`;
  }
  return date.toLocaleDateString("es-PE", { day: "2-digit", month: "2-digit", year: "2-digit" });
}

async function getJson(path: string, signal: AbortSignal): Promise<unknown> {
  const response = await fetch(`${apiBaseUrl}${path}`, {
    signal,
    headers: { Accept: "application/json" },
  });
  if (!response.ok) {
    const messages: Record<number, string> = {
      401: "Inicia sesión nuevamente para cargar el resumen.",
      403: "Tu cuenta no tiene permisos para ver este resumen.",
      503: "No se pudo conectar con el servidor. Inténtalo nuevamente en unos minutos.",
    };
    throw new Error(
      messages[response.status] ??
        "No se pudo cargar el resumen. Vuelve a intentarlo en unos minutos.",
    );
  }
  return response.json();
}

function parseSummary(body: unknown): Summary {
  const parsed = (body ?? {}) as Partial<Summary>;
  return {
    ingresosMensuales: Array.isArray(parsed.ingresosMensuales) ? parsed.ingresosMensuales : [],
    actividad: Array.isArray(parsed.actividad) ? parsed.actividad : [],
    detalle: parsed.detalle && typeof parsed.detalle === "object" ? parsed.detalle : null,
  };
}

/** Métricas del mes elegido: ingresos frente al mes anterior y movimiento de membresías. */
function buildMetrics(
  bars: MonthBar[],
  selected: string,
  today: string,
  memberships: DashboardMembership[],
  detail: MonthDetail | null,
): Metric[] {
  const index = bars.findIndex((bar) => bar.key === selected);
  const bar = bars[index];
  const previous = index > 0 ? bars[index - 1].amount : null;
  const growth = previous ? (bar.amount / previous - 1) * 100 : null;
  const isCurrent = selected === today.slice(0, 7);
  const month = bar.name.split(" ")[0];
  const reference = isCurrent ? today : lastDay(selected);

  return [
    {
      label: "Clientes activos",
      value: String(activeClientsOn(reference, memberships)),
      detail: isCurrent ? "Con membresía vigente hoy" : `Al cierre de ${month}`,
    },
    {
      label: isCurrent ? "Ingresos del mes" : `Ingresos de ${month}`,
      value: formatMoney(bar.amount),
      detail:
        growth === null
          ? isCurrent
            ? "Mes en curso"
            : "Sin ingresos el mes anterior"
          : `${growth >= 0 ? "+" : ""}${growth.toFixed(1)}% vs. mes anterior`,
      negative: growth !== null && growth < 0,
    },
    {
      label: "Nuevas membresías",
      value: detail ? String(detail.nuevasMembresias) : "—",
      detail: isCurrent ? "Durante este mes" : `Durante ${month}`,
    },
    isCurrent
      ? {
          label: "Membresías por vencer",
          value: String(endingBetween(today, addDays(today, 7), memberships)),
          detail: "Próximos 7 días",
        }
      : {
          label: "Membresías vencidas",
          value: String(endingBetween(`${selected}-01`, lastDay(selected), memberships)),
          detail: `Terminaron en ${month}`,
        },
  ];
}

function IncomeChart({
  bars,
  selected,
  onSelect,
}: {
  bars: MonthBar[];
  selected: string;
  onSelect: (key: string) => void;
}) {
  const max = Math.max(...bars.map((item) => item.amount), 1);
  return (
    <figure
      aria-labelledby="income-chart-title"
      className="min-w-0 rounded-statistic border border-dashboard-line bg-white px-5 py-4.75"
    >
      <figcaption>
        <h2 id="income-chart-title">Ingresos mensuales</h2>
        <p className="mt-1.75 text-xs text-muted">
          Matrículas + ventas · pulsa un mes para ver su resumen
        </p>
      </figcaption>
      <div className="mt-6.25 grid h-53 grid-cols-12 items-end gap-3 max-sm:gap-1.5">
        {bars.map((bar) => {
          const active = bar.key === selected;
          return (
            <button
              key={bar.key || bar.label}
              type="button"
              disabled={!bar.key}
              aria-pressed={active}
              aria-label={
                bar.key ? `Ver resumen de ${bar.name}: ${formatMoney(bar.amount)}` : undefined
              }
              title={bar.key ? `${bar.name}: ${formatMoney(bar.amount)}` : undefined}
              onClick={() => onSelect(bar.key)}
              className="group flex h-full min-w-0 cursor-pointer flex-col items-center justify-end gap-3 rounded-control
                focus-visible:outline-2 focus-visible:outline-brand-start disabled:cursor-default"
            >
              <span
                style={{
                  height: `${bar.amount > 0 ? Math.max(8, (bar.amount / max) * 180) : 4}px`,
                }}
                className={`block w-7 max-w-full rounded-control transition-colors ${
                  active ? "bg-status-success" : "bg-line group-hover:bg-muted"
                }`}
              />
              <span className={`text-[9px] ${active ? "font-bold text-ink" : "text-muted"}`}>
                {bar.label}
              </span>
            </button>
          );
        })}
      </div>
    </figure>
  );
}

function MonthDetailCard({ name, detail }: { name: string; detail: MonthDetail | null }) {
  const items = detail
    ? [
        ["Matrículas", formatMoney(detail.ingresosMatriculas), `${detail.pagos} pagos`],
        ["Ventas", formatMoney(detail.ingresosVentas), `${detail.ventas} ventas`],
        ["Nuevos clientes", String(detail.nuevosClientes), "Registrados en el mes"],
        ["Asistencias", String(detail.asistencias), "Ingresos y sesiones"],
      ]
    : [];
  return (
    <section
      aria-labelledby="month-detail-title"
      className="mt-4.5 rounded-statistic border border-dashboard-line bg-white px-5 py-4.75"
    >
      <h2 id="month-detail-title" className="first-letter:uppercase">
        Detalle de {name}
      </h2>
      {!detail ? (
        <p className="mt-4 text-sm text-muted">Cargando detalle…</p>
      ) : (
        <>
          <dl className="mt-5 grid grid-cols-4 gap-4 max-lg:grid-cols-2">
            {items.map(([label, value, hint]) => (
              <div key={label} className="rounded-control bg-dashboard-canvas/60 p-3.5">
                <dt className="text-xs text-muted">{label}</dt>
                <dd className="mt-1.5 text-lg">{value}</dd>
                <dd className="text-[11px] text-muted">{hint}</dd>
              </div>
            ))}
          </dl>
          <p className="mt-4 text-xs text-muted">
            Pagos por método:{" "}
            {detail.metodosPago.length
              ? detail.metodosPago
                  .map((item) => `${item.metodo} ${formatMoney(item.total)} (${item.cantidad})`)
                  .join(" · ")
              : "sin pagos de membresía"}
          </p>
        </>
      )}
    </section>
  );
}

export function AdminDashboard() {
  const [today, setToday] = useState<string | null>(null);
  const [selected, setSelected] = useState<string | null>(null);
  const [memberships, setMemberships] = useState<DashboardMembership[]>([]);
  const [summary, setSummary] = useState<Summary | null>(null);
  const [summaryMonth, setSummaryMonth] = useState<string | null>(null);
  const [error, setError] = useState("");

  // Membresías (para clientes activos y vencimientos) y el mes de hoy, una sola vez.
  useEffect(() => {
    const controller = new AbortController();
    const now = localDate(new Date());
    getJson("/api/membresias", controller.signal)
      .then((body) => {
        setMemberships(Array.isArray(body) ? (body as DashboardMembership[]) : []);
        setToday(now);
        setSelected(now.slice(0, 7));
      })
      .catch((caught) => {
        if (!controller.signal.aborted)
          setError(caught instanceof Error ? caught.message : "No se pudo cargar el resumen.");
      });
    return () => controller.abort();
  }, []);

  // Resumen del mes elegido (ingresos de 12 meses, detalle y actividad de ese mes).
  useEffect(() => {
    if (!selected) return;
    const controller = new AbortController();
    getJson(`/api/resumen?mes=${selected}`, controller.signal)
      .then((body) => {
        setSummary(parseSummary(body));
        setSummaryMonth(selected);
      })
      .catch((caught) => {
        if (!controller.signal.aborted)
          setError(caught instanceof Error ? caught.message : "No se pudo cargar el resumen.");
      });
    return () => controller.abort();
  }, [selected]);

  const ready = today && selected && summary;
  const bars = ready ? incomeBars(today, summary.ingresosMensuales) : [];
  const current = today?.slice(0, 7);
  const selectedName = selected ? monthName(selected) : "";
  const upToDate = summaryMonth === selected;
  const metrics: Metric[] = ready
    ? buildMetrics(bars, selected, today, memberships, upToDate ? summary.detalle : null)
    : ["Clientes activos", "Ingresos del mes", "Nuevas membresías", "Membresías por vencer"].map(
        (label) => ({ label, value: "—", detail: "" }),
      );
  const activity = upToDate && summary ? summary.actividad : [];

  return (
    <section className="pt-4.25">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h1 className="text-base">Resumen general</h1>
          {selected && (
            <p className="mt-1 text-sm text-muted" aria-live="polite">
              {selected === current ? "Mes actual: " : "Mostrando "}
              <strong className="font-semibold text-ink">{selectedName}</strong>
            </p>
          )}
        </div>
        {selected && current && selected !== current && (
          <Button small variant="outline" onClick={() => setSelected(current)}>
            Volver al mes actual
          </Button>
        )}
      </div>
      {error && (
        <p role="alert" className="mt-4 text-sm text-brand-start">
          {error}
        </p>
      )}
      <div className="mt-8 grid grid-cols-4 gap-3.5 max-xl:grid-cols-2 max-sm:grid-cols-1">
        {metrics.map((metric) => (
          <div
            key={metric.label}
            className="flex min-h-29.5 justify-between gap-2 rounded-statistic border border-dashboard-line bg-white p-4.5"
          >
            <div>
              <h2 className="text-sm text-muted">{metric.label}</h2>
              <p className="mt-2.5 text-2xl">{metric.value}</p>
              <p
                className={`mt-2.5 text-xs ${metric.negative ? "text-brand-start" : "text-status-success"}`}
              >
                {metric.detail}
              </p>
            </div>
            <span className="relative mt-0.5 size-8 shrink-0">
              <Image src="/dashboard/metric-circle.svg" alt="" width={32} height={32} />
              <span
                aria-hidden="true"
                className="absolute inset-0 flex items-center justify-center text-sm text-status-success"
              >
                ↗
              </span>
            </span>
          </div>
        ))}
      </div>
      <div className="mt-4.5 grid grid-cols-[741fr_340fr] gap-4.5 max-xl:grid-cols-1">
        {ready ? (
          <IncomeChart bars={bars} selected={selected} onSelect={setSelected} />
        ) : (
          <div className="h-82.5 rounded-statistic border border-dashboard-line bg-white" />
        )}
        <section
          aria-labelledby="recent-activity-title"
          className="min-h-82.5 rounded-statistic border border-dashboard-line bg-white px-5 py-4.75"
        >
          <h2 id="recent-activity-title">
            {selected === current ? "Actividad reciente" : `Actividad de ${selectedName}`}
          </h2>
          {activity.length === 0 ? (
            <p className="mt-6.75 text-sm text-muted">
              {!upToDate ? "Cargando actividad…" : "Sin actividad en este mes."}
            </p>
          ) : (
            <ul className="mt-6.75 flex flex-col gap-6">
              {activity.map((item, index) => (
                <li key={index} className="flex items-center justify-between gap-3">
                  <div>
                    <p className="text-[11px]">{item.titulo}</p>
                    <p className="mt-1.25 text-xs text-muted">{item.detalle}</p>
                  </div>
                  <span className="shrink-0 text-[10px] text-muted">
                    {relativeTime(item.fecha)}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>
      {selected && (
        <MonthDetailCard
          name={selectedName}
          detail={upToDate ? (summary?.detalle ?? null) : null}
        />
      )}
    </section>
  );
}
