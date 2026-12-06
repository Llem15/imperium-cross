"use client";

import { useCallback, useEffect, useState, useSyncExternalStore } from "react";
import { RoutineBadge, SearchField, StatusBadge } from "@/components/dashboard/dashboard-ui";
import {
  Button,
  DataTable,
  Details,
  ManagementPanel,
  RecordForm,
  RowAction,
} from "@/components/dashboard/management-ui";
import { apiRequest } from "@/features/api/api-request";
import { membershipBadge, sessionRange, weekdayName } from "@/features/members/member-portal-model";

/** Respuestas de /api/entrenador/* (ver backend/.../portal). */
type TrainerClient = {
  idCliente: number;
  nombres: string;
  apellidos: string;
  correo: string;
  telefono: string | null;
  objetivo: string | null;
  rutina: string;
  nombrePlan: string | null;
  estadoMembresia: string | null;
  fechaFin: string | null;
  ultimaNotaFecha: string | null;
  ultimaNota: string | null;
};

type TrackingNote = {
  idNota: number;
  idCliente: number;
  fecha: string;
  nota: string;
  entrenador: string;
  propia: boolean;
};

type TrainerSession = {
  idSesion: number;
  fecha: string;
  horaInicio: string;
  idCliente: number;
  cliente: string;
  nombrePlan: string;
};

type Row = TrainerClient & { id: string };

const noSubscription = () => () => {};

function today() {
  const now = new Date();
  return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, "0")}-${String(now.getDate()).padStart(2, "0")}`;
}

const fullName = (client: TrainerClient) => `${client.nombres} ${client.apellidos}`;

function matches(client: TrainerClient, query: string) {
  const text = query.trim().toLowerCase();
  return !text || `${fullName(client)} ${client.correo}`.toLowerCase().includes(text);
}

/** Clientes asignados al entrenador que inició sesión. */
function useTrainerClients() {
  const [clients, setClients] = useState<Row[]>([]);
  const [status, setStatus] = useState<{ loading: boolean; error: string }>({
    loading: true,
    error: "",
  });
  const [version, setVersion] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    apiRequest<TrainerClient[]>("/api/entrenador/clientes", { signal: controller.signal })
      .then((rows) => {
        setClients(rows.map((row) => ({ ...row, id: String(row.idCliente) })));
        setStatus({ loading: false, error: "" });
      })
      .catch((cause) => {
        if (controller.signal.aborted) return;
        setStatus({
          loading: false,
          error: cause instanceof Error ? cause.message : "No se pudieron cargar tus clientes.",
        });
      });
    return () => controller.abort();
  }, [version]);
  const reload = useCallback(() => setVersion((current) => current + 1), []);
  return { clients, ...status, reload };
}

function Status({ loading, error }: { loading: boolean; error: string }) {
  if (loading)
    return (
      <p role="status" className="mt-6 text-sm text-muted">
        Cargando…
      </p>
    );
  if (error)
    return (
      <p role="alert" className="mt-6 text-sm text-brand-start">
        {error}
      </p>
    );
  return null;
}

function NoteHistory({ client }: { client: TrainerClient }) {
  const [notes, setNotes] = useState<TrackingNote[] | null>(null);
  const [error, setError] = useState("");
  useEffect(() => {
    const controller = new AbortController();
    apiRequest<TrackingNote[]>(`/api/entrenador/clientes/${client.idCliente}/seguimiento`, {
      signal: controller.signal,
    })
      .then(setNotes)
      .catch((cause) => {
        if (!controller.signal.aborted)
          setError(cause instanceof Error ? cause.message : "No se pudo cargar el seguimiento.");
      });
    return () => controller.abort();
  }, [client.idCliente]);
  if (error) return <p className="px-6 text-sm text-brand-start">{error}</p>;
  if (!notes) return <p className="px-6 text-sm text-muted">Cargando…</p>;
  if (!notes.length) return <p className="px-6 text-sm text-muted">Todavía no hay notas.</p>;
  return (
    <ul className="space-y-5 px-6">
      {notes.map((note) => (
        <li key={note.idNota} className="rounded-control border border-line p-4 text-sm">
          <p className="text-xs text-muted">
            {note.fecha} · {note.entrenador}
          </p>
          <p className="mt-2 whitespace-pre-wrap">{note.nota}</p>
        </li>
      ))}
    </ul>
  );
}

/**
 * Sesiones que ya empezaron y siguen sin marcar: el entrenador indica si el cliente asistió
 * (cuenta como asistencia del cliente) o no.
 */
function SessionsToMark() {
  const [sessions, setSessions] = useState<(TrainerSession & { id: string })[]>([]);
  const [status, setStatus] = useState({ loading: true, error: "" });
  const [saving, setSaving] = useState<number | null>(null);
  const [message, setMessage] = useState("");
  const [version, setVersion] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    apiRequest<TrainerSession[]>("/api/entrenador/sesiones/por-marcar", {
      signal: controller.signal,
    })
      .then((rows) => {
        setSessions(rows.map((row) => ({ ...row, id: String(row.idSesion) })));
        setStatus({ loading: false, error: "" });
      })
      .catch((cause) => {
        if (controller.signal.aborted) return;
        setStatus({
          loading: false,
          error: cause instanceof Error ? cause.message : "No se pudieron cargar tus sesiones.",
        });
      });
    return () => controller.abort();
  }, [version]);

  async function mark(session: TrainerSession, attended: boolean) {
    setSaving(session.idSesion);
    setMessage("");
    try {
      await apiRequest(`/api/entrenador/sesiones/${session.idSesion}/asistencia`, {
        method: "POST",
        body: JSON.stringify({ asistio: attended }),
      });
      setMessage(
        `${session.cliente}: ${attended ? "asistencia registrada" : "marcado como ausente"}.`,
      );
      setVersion((current) => current + 1);
    } catch (cause) {
      setMessage(cause instanceof Error ? cause.message : "No se pudo marcar la sesión.");
    } finally {
      setSaving(null);
    }
  }

  return (
    <section className="mt-10" aria-labelledby="trainer-mark-title">
      <h2 id="trainer-mark-title">Asistencia de mis clientes</h2>
      <p className="mt-1.25 text-sm text-line">
        {sessions.length
          ? `${sessions.length} sesiones ya empezaron y falta marcar si el cliente asistió`
          : "No tienes sesiones pendientes de marcar"}
      </p>
      <Status {...status} />
      {message && (
        <p role="status" className="mt-3 text-sm">
          {message}
        </p>
      )}
      {sessions.length > 0 && (
        <DataTable
          rows={sessions}
          caption="Sesiones por marcar"
          columns={[
            {
              label: "Fecha",
              render: (row) => `${weekdayName(isoWeekday(row.fecha))} ${row.fecha}`,
            },
            { label: "Hora", render: (row) => sessionRange(row.horaInicio) },
            { label: "Cliente", render: (row) => row.cliente },
            {
              label: "¿Asistió?",
              render: (row) => (
                <div className="flex gap-2">
                  <Button
                    small
                    disabled={saving !== null}
                    onClick={() => void mark(row, true)}
                    aria-label={`${row.cliente} asistió`}
                  >
                    Asistió
                  </Button>
                  <Button
                    variant="outline"
                    small
                    disabled={saving !== null}
                    onClick={() => void mark(row, false)}
                    aria-label={`${row.cliente} no asistió`}
                  >
                    No asistió
                  </Button>
                </div>
              ),
            },
          ]}
        />
      )}
    </section>
  );
}

/** Agenda de /api/entrenador/sesiones: sesiones reservadas de las próximas dos semanas. */
function UpcomingSessions() {
  const [sessions, setSessions] = useState<(TrainerSession & { id: string })[]>([]);
  const [status, setStatus] = useState({ loading: true, error: "" });
  useEffect(() => {
    const controller = new AbortController();
    apiRequest<TrainerSession[]>("/api/entrenador/sesiones", { signal: controller.signal })
      .then((rows) => {
        setSessions(rows.map((row) => ({ ...row, id: String(row.idSesion) })));
        setStatus({ loading: false, error: "" });
      })
      .catch((cause) => {
        if (controller.signal.aborted) return;
        setStatus({
          loading: false,
          error: cause instanceof Error ? cause.message : "No se pudo cargar tu agenda.",
        });
      });
    return () => controller.abort();
  }, []);
  return (
    <section className="mt-10" aria-labelledby="trainer-sessions-title">
      <h2 id="trainer-sessions-title">Próximas sesiones</h2>
      <p className="mt-1.25 text-sm text-line">
        {sessions.length} sesiones reservadas en los próximos 14 días
      </p>
      <Status {...status} />
      <DataTable
        rows={sessions}
        caption="Próximas sesiones"
        columns={[
          {
            label: "Fecha",
            render: (row) => `${weekdayName(isoWeekday(row.fecha))} ${row.fecha}`,
          },
          { label: "Hora", render: (row) => sessionRange(row.horaInicio) },
          { label: "Cliente", render: (row) => row.cliente },
          { label: "Plan", render: (row) => row.nombrePlan },
        ]}
      />
    </section>
  );
}

/** "2026-12-07" → 1 (lunes) … 7 (domingo), sin depender de la zona horaria. */
function isoWeekday(date: string) {
  const [year, month, day] = date.split("-").map(Number);
  return ((new Date(Date.UTC(year, month - 1, day)).getUTCDay() + 6) % 7) + 1;
}

export function TrainerClients() {
  const { clients, loading, error } = useTrainerClients();
  const [query, setQuery] = useState("");
  const [selected, setSelected] = useState<TrainerClient | null>(null);
  const rows = clients.filter((client) => matches(client, query));
  return (
    <>
      <ManagementPanel
        title="Mis clientes"
        subtitle={`Tienes ${clients.length} clientes asignados`}
        actions={<SearchField value={query} onChange={setQuery} />}
      >
        <Status loading={loading} error={error} />
        <DataTable
          rows={rows}
          caption="Mis clientes"
          columns={[
            { label: "Nombres", render: (row) => row.nombres },
            { label: "Apellidos", render: (row) => row.apellidos },
            { label: "Rutina actual", render: (row) => <RoutineBadge>{row.rutina}</RoutineBadge> },
            {
              label: "Último seguimiento",
              render: (row) => row.ultimaNotaFecha ?? "Sin seguimiento",
            },
            {
              label: "Acciones",
              render: (row) => (
                <RowAction
                  kind="view"
                  label={`Ver a ${fullName(row)}`}
                  onClick={() => setSelected(row)}
                />
              ),
            },
          ]}
        />
        <SessionsToMark />
        <UpcomingSessions />
      </ManagementPanel>
      {selected && (
        <Details title={fullName(selected)} onClose={() => setSelected(null)}>
          <dl className="space-y-4 px-6 text-sm">
            {[
              ["Correo", selected.correo],
              ["Teléfono", selected.telefono ?? "—"],
              ["Objetivo", selected.objetivo ?? "—"],
              ["Rutina", selected.rutina],
              ["Plan", selected.nombrePlan ?? "Sin membresía"],
              ["Vencimiento", selected.fechaFin ?? "—"],
            ].map(([label, value]) => (
              <div key={label} className="flex justify-between gap-5">
                <dt className="text-muted">{label}</dt>
                <dd className="text-right break-all">{value}</dd>
              </div>
            ))}
            <div className="flex justify-between gap-5">
              <dt className="text-muted">Membresía</dt>
              <dd>
                <StatusBadge {...membershipBadge(selected.estadoMembresia ?? undefined)} />
              </dd>
            </div>
          </dl>
          <h3 className="mt-8 mb-4 px-6 font-bold">Seguimiento</h3>
          <NoteHistory client={selected} />
        </Details>
      )}
    </>
  );
}

export function TrainerTracking() {
  const { clients, loading, error, reload } = useTrainerClients();
  const [query, setQuery] = useState("");
  const [viewing, setViewing] = useState<TrainerClient | null>(null);
  const [editing, setEditing] = useState<{ client: TrainerClient; note?: TrackingNote } | null>(
    null,
  );
  const [editError, setEditError] = useState("");
  const rows = clients.filter((client) => matches(client, query));
  // La fecha se lee solo en el navegador; en el prerender queda vacía (Cache Components).
  const currentDay = useSyncExternalStore(noSubscription, today, () => "");

  async function openLatestNote(client: TrainerClient) {
    setEditError("");
    try {
      const notes = await apiRequest<TrackingNote[]>(
        `/api/entrenador/clientes/${client.idCliente}/seguimiento`,
      );
      const own = notes.find((note) => note.propia);
      if (!own) {
        setEditError(`No tienes notas propias de ${fullName(client)} para editar.`);
        return;
      }
      setEditing({ client, note: own });
    } catch (cause) {
      setEditError(cause instanceof Error ? cause.message : "No se pudo cargar la nota.");
    }
  }

  async function save(values: Record<string, string>) {
    if (!editing) return;
    const body = JSON.stringify({ fecha: values.fecha, nota: values.nota });
    try {
      if (editing.note) {
        await apiRequest(`/api/entrenador/seguimiento/${editing.note.idNota}`, {
          method: "PUT",
          body,
        });
      } else {
        await apiRequest(`/api/entrenador/clientes/${editing.client.idCliente}/seguimiento`, {
          method: "POST",
          body,
        });
      }
      setEditing(null);
      reload();
    } catch (cause) {
      return cause instanceof Error ? cause.message : "No se pudo guardar la nota.";
    }
  }

  return (
    <>
      <ManagementPanel
        title="Seguimiento"
        subtitle="Progreso y observaciones de tus clientes"
        actions={<SearchField value={query} onChange={setQuery} />}
      >
        <Status loading={loading} error={error || editError} />
        <DataTable
          rows={rows}
          caption="Seguimiento de clientes"
          columns={[
            { label: "Cliente", render: (row) => fullName(row) },
            { label: "Rutina actual", render: (row) => row.rutina },
            {
              label: "Última nota",
              render: (row) => <p className="max-w-48 truncate">{row.ultimaNota ?? "Sin notas"}</p>,
            },
            { label: "Fecha", render: (row) => row.ultimaNotaFecha ?? "—" },
            {
              label: "Estado",
              render: (row) => (
                <StatusBadge
                  status={row.ultimaNotaFecha === currentDay ? "active" : "pending"}
                  label={
                    !row.ultimaNotaFecha
                      ? "Sin iniciar"
                      : row.ultimaNotaFecha === currentDay
                        ? "Al día"
                        : "Pendiente"
                  }
                />
              ),
            },
            {
              label: "Acciones",
              render: (row) => (
                <div className="flex gap-3">
                  <RowAction
                    kind="view"
                    label={`Ver seguimiento de ${fullName(row)}`}
                    onClick={() => setViewing(row)}
                  />
                  <RowAction
                    kind="add"
                    label={`Agregar nota a ${fullName(row)}`}
                    onClick={() => setEditing({ client: row })}
                  />
                  <RowAction
                    kind="edit"
                    label={`Editar tu última nota de ${fullName(row)}`}
                    disabled={!row.ultimaNotaFecha}
                    onClick={() => void openLatestNote(row)}
                  />
                </div>
              ),
            },
          ]}
        />
      </ManagementPanel>
      {viewing && (
        <Details title={`Seguimiento de ${fullName(viewing)}`} onClose={() => setViewing(null)}>
          <NoteHistory client={viewing} />
        </Details>
      )}
      {editing && (
        <RecordForm
          title="Seguimiento"
          subtitle={fullName(editing.client)}
          fields={[
            { name: "fecha", label: "Fecha", type: "date", wide: true },
            { name: "nota", label: "Nota", type: "textarea", wide: true, maxLength: 500 },
          ]}
          initialValues={{
            fecha: editing.note?.fecha ?? currentDay,
            nota: editing.note?.nota ?? "",
          }}
          onClose={() => setEditing(null)}
          onSubmit={save}
        />
      )}
    </>
  );
}
