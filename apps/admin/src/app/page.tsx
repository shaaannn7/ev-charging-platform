'use client';

import { useState, type ReactNode } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { useReducedMotion } from 'motion/react';
import { z } from 'zod';
import { DEFAULT_BRAND_CONFIG } from '@evplatform/brand-config';
import { ShieldCheck, Activity, GitMerge, AlertTriangle, FileText, Database } from 'lucide-react';
import { AnimatedNavTab, AnimatedSectionPanel } from '../components/animate-ui/primitives';
import CountUp from '../components/react-bits/CountUp/CountUp';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE_URL ?? 'http://127.0.0.1:4000/api/v1';

const tokenSchema = z.object({
  token: z.string().min(10, 'Paste a valid admin Bearer JWT'),
});

type TabKey = 'dashboard' | 'stations' | 'merge' | 'vehicles' | 'operators' | 'reports' | 'sync' | 'audit';

async function apiFetch<T>(path: string, token: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(init?.headers ?? {}),
    },
  });
  const json = (await res.json()) as { data?: T; error?: { code?: string; message?: string } };
  if (!res.ok) {
    throw new Error(`${res.status} ${json.error?.code ?? ''}: ${json.error?.message ?? 'Request failed'}`);
  }
  return json.data as T;
}

function QueryStatus({
  isLoading,
  error,
  empty,
  emptyText,
}: {
  isLoading: boolean;
  error: unknown;
  empty: boolean;
  emptyText: string;
}): ReactNode {
  if (isLoading) return <p className="text-sm text-[#9299A3]">Loading records</p>;
  if (error) {
    return (
      <p className="rounded-xl bg-[#1A1D22] px-4 py-3 text-sm text-[#F07878]">
        {error instanceof Error ? error.message : 'Request failed'}
      </p>
    );
  }
  if (empty) return <p className="text-sm text-[#9299A3]">{emptyText}</p>;
  return null;
}

export default function AdminConsole() {
  // Token lives strictly in React memory — never persisted to localStorage or cookies.
  const [token, setToken] = useState('');
  const [tab, setTab] = useState<TabKey>('dashboard');
  const reducedMotion = useReducedMotion();
  const qc = useQueryClient();

  const form = useForm<{ token: string }>({
    resolver: zodResolver(tokenSchema),
    defaultValues: { token: '' },
  });

  const dashboard = useQuery({
    queryKey: ['admin', 'dashboard', token],
    queryFn: () =>
      apiFetch<{
        counts: Record<string, number>;
        freshnessBreakdown: Array<{ status: string; count: number }>;
        pilotDensity: Array<{ slug: string; name: string; station_count: number }>;
      }>('/admin/dashboard', token),
    enabled: Boolean(token) && tab === 'dashboard',
  });

  const reports = useQuery({
    queryKey: ['admin', 'reports', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; station_name: string; category: string; description: string | null; status: string }>>(
        '/admin/reports',
        token,
      ),
    enabled: Boolean(token) && tab === 'reports',
  });

  const stations = useQuery({
    queryKey: ['admin', 'stations', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; name: string; city: string; source_type: string; freshness_status: string }>>(
        '/admin/stations',
        token,
      ),
    enabled: Boolean(token) && tab === 'stations',
  });

  const mergeQueue = useQuery({
    queryKey: ['admin', 'merge', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; station_a_name: string; station_b_name: string; distance_meters: number; status: string }>>(
        '/admin/stations/merge',
        token,
      ),
    enabled: Boolean(token) && tab === 'merge',
  });

  const operators = useQuery({
    queryKey: ['admin', 'operators', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; name: string; provider_key: string; is_sandbox: boolean; circuit_state: string | null; has_credentials: boolean }>>(
        '/admin/operators',
        token,
      ),
    enabled: Boolean(token) && tab === 'operators',
  });

  const vehicles = useQuery({
    queryKey: ['admin', 'vehicles', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; make: string; model: string; variant: string; spec_status: string; source_type: string }>>(
        '/admin/vehicles',
        token,
      ),
    enabled: Boolean(token) && tab === 'vehicles',
  });

  const syncLogs = useQuery({
    queryKey: ['admin', 'sync-logs', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; provider_key: string; job_type: string; records_received: number; records_processed: number; status: string }>>(
        '/admin/sync-logs',
        token,
      ),
    enabled: Boolean(token) && tab === 'sync',
  });

  const auditLogs = useQuery({
    queryKey: ['admin', 'audit-logs', token],
    queryFn: () =>
      apiFetch<Array<{ id: string; action: string; entity_type: string; entity_id: string | null; created_at: string }>>(
        '/admin/audit-logs',
        token,
      ),
    enabled: Boolean(token) && tab === 'audit',
  });

  const moderateMut = useMutation({
    mutationFn: ({ id, decision }: { id: string; decision: 'APPROVED' | 'REJECTED' | 'DUPLICATE_FLAGGED' }) =>
      apiFetch(`/admin/reports/${id}`, token, { method: 'PATCH', body: JSON.stringify({ decision }) }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['admin', 'reports'] }),
  });

  const navItems: Array<{ key: TabKey; label: string; icon: typeof Activity }> = [
    { key: 'dashboard', label: 'Dashboard', icon: Activity },
    { key: 'stations', label: 'Stations', icon: Database },
    { key: 'merge', label: 'Merge queue', icon: GitMerge },
    { key: 'vehicles', label: 'Vehicles', icon: ShieldCheck },
    { key: 'operators', label: 'Operators', icon: ShieldCheck },
    { key: 'reports', label: 'Reports', icon: AlertTriangle },
    { key: 'sync', label: 'Sync logs', icon: Activity },
    { key: 'audit', label: 'Audit log', icon: FileText },
  ];

  const activeNav = navItems.find((n) => n.key === tab) ?? navItems[0]!;

  return (
    <div className="flex min-h-screen bg-[#090A0C] text-[#F5F6F7]">
      <aside className="w-60 shrink-0 bg-[#121418] p-4">
        <div className="mb-6 px-3">
          <p className="text-xs font-medium text-[#9299A3]">Operations</p>
          <h1 className="mt-1 text-base font-medium text-[#F5F6F7]">
            {DEFAULT_BRAND_CONFIG.displayName} admin
          </h1>
        </div>
        <nav className="space-y-1" aria-label="Admin sections">
          {navItems.map(({ key, label, icon: Icon }) => (
            <AnimatedNavTab
              key={key}
              active={tab === key}
              onClick={() => setTab(key)}
              icon={<Icon className="h-4 w-4" strokeWidth={1.5} aria-hidden="true" />}
              label={label}
            />
          ))}
        </nav>
      </aside>

      <main className="flex-1 p-8">
        <div className="mx-auto max-w-[1440px]">
          {!token ? (
            <AnimatedSectionPanel panelKey="auth">
              <section className="max-w-lg rounded-2xl bg-[#121418] p-6">
                <h2 className="text-xl font-medium text-[#F5F6F7]">Admin sign in</h2>
                <p className="mt-2 text-sm leading-relaxed text-[#9299A3]">
                  All <code>/api/v1/admin/*</code> routes enforce RBAC server-side (HTTP 403 for non-admins).
                  Only real database records are shown.
                </p>
                <form
                  className="mt-6 space-y-4"
                  onSubmit={form.handleSubmit((vals) => setToken(vals.token.trim()))}
                >
                  <div>
                    <label htmlFor="admin-token" className="block text-xs font-medium text-[#9299A3]">
                      Bearer access token
                    </label>
                    <input
                      id="admin-token"
                      type="password"
                      autoComplete="off"
                      {...form.register('token')}
                      className="mt-2 w-full rounded-xl border border-[#6E7785] bg-[#1A1D22] px-3 py-2.5 text-sm text-[#F5F6F7] focus:border-[#8AE0A3] focus:outline-none"
                      placeholder="Paste admin JWT"
                    />
                    {form.formState.errors.token && (
                      <p className="mt-1.5 text-xs text-[#F07878]">{form.formState.errors.token.message}</p>
                    )}
                  </div>
                  <button
                    type="submit"
                    className="pressable min-h-[44px] cursor-pointer rounded-xl bg-[#8AE0A3] px-5 py-2 text-sm font-medium text-[#090A0C]"
                  >
                    Connect console
                  </button>
                </form>
              </section>
            </AnimatedSectionPanel>
          ) : (
            <div className="space-y-6">
              <header className="flex items-center justify-between pb-2">
                <h2 className="text-2xl font-medium tracking-tight text-[#F5F6F7]">{activeNav.label}</h2>
                <button
                  type="button"
                  onClick={() => setToken('')}
                  className="pressable min-h-[44px] cursor-pointer rounded-xl border border-[#6E7785] bg-[#1A1D22] px-4 text-xs font-medium text-[#F5F6F7]"
                >
                  Disconnect
                </button>
              </header>

              <AnimatedSectionPanel panelKey={tab}>
                {tab === 'dashboard' && (
                  <section aria-live="polite" className="space-y-6">
                    <QueryStatus
                      isLoading={dashboard.isLoading}
                      error={dashboard.error}
                      empty={Boolean(dashboard.data && Object.keys(dashboard.data.counts).length === 0)}
                      emptyText="No database metrics available yet"
                    />
                    {dashboard.data && (
                      <>
                        <div className="grid grid-cols-2 gap-4 md:grid-cols-4">
                          {Object.entries(dashboard.data.counts).map(([k, v]) => (
                            <div key={k} className="rounded-2xl bg-[#121418] p-5">
                              <p className="text-xs text-[#9299A3]">
                                {k.replace(/_/g, ' ').replace(/^./, (ch) => ch.toUpperCase())}
                              </p>
                              <p className="mt-2 font-mono text-2xl font-medium tabular-nums text-[#F5F6F7]">
                                <CountUp
                                  to={v}
                                  duration={reducedMotion ? 0 : 0.65}
                                  easing="easeOut"
                                  separator=","
                                  trigger="load"
                                />
                              </p>
                            </div>
                          ))}
                        </div>
                        <div className="rounded-2xl bg-[#121418] p-5">
                          <h3 className="text-sm font-medium text-[#F5F6F7]">
                            Pilot region density
                          </h3>
                          <div className="mt-4 grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
                            {dashboard.data.pilotDensity.map((p) => (
                              <div key={p.slug} className="flex items-center justify-between rounded-xl bg-[#1A1D22] px-4 py-3 text-sm">
                                <span className="text-[#F5F6F7]">{p.name}</span>
                                <span className="font-mono font-medium tabular-nums text-[#8AE0A3]">
                                  <CountUp
                                    to={p.station_count}
                                    duration={reducedMotion ? 0 : 0.5}
                                    easing="easeOut"
                                    trigger="load"
                                  />
                                </span>
                              </div>
                            ))}
                          </div>
                        </div>
                      </>
                    )}
                  </section>
                )}

                {tab === 'reports' && (
                  <section className="space-y-3">
                    <QueryStatus
                      isLoading={reports.isLoading}
                      error={reports.error}
                      empty={reports.data?.length === 0}
                      emptyText="No community reports queued"
                    />
                    {reports.data?.map((r) => (
                      <div key={r.id} className="flex flex-wrap items-center justify-between gap-4 rounded-2xl bg-[#121418] p-5">
                        <div>
                          <p className="text-sm font-medium text-[#F5F6F7]">{r.station_name}</p>
                          <p className="mt-1 text-xs text-[#9299A3]">
                            {r.category} · {r.status}{r.description ? ` — ${r.description}` : ''}
                          </p>
                        </div>
                        {r.status === 'PENDING' && (
                          <div className="flex gap-2">
                            <button
                              type="button"
                              onClick={() => moderateMut.mutate({ id: r.id, decision: 'APPROVED' })}
                              className="pressable min-h-[44px] cursor-pointer rounded-xl bg-[#8AE0A3] px-4 text-xs font-medium text-[#090A0C]"
                            >
                              Approve
                            </button>
                            <button
                              type="button"
                              onClick={() => moderateMut.mutate({ id: r.id, decision: 'REJECTED' })}
                              className="pressable min-h-[44px] cursor-pointer rounded-xl border border-[#6E7785] bg-[#1A1D22] px-4 text-xs font-medium text-[#F07878]"
                            >
                              Reject
                            </button>
                          </div>
                        )}
                      </div>
                    ))}
                  </section>
                )}

                {tab === 'stations' && (
                  <section className="space-y-2">
                    <QueryStatus
                      isLoading={stations.isLoading}
                      error={stations.error}
                      empty={stations.data?.length === 0}
                      emptyText="No stations found"
                    />
                    {stations.data?.map((s) => (
                      <div key={s.id} className="flex items-center justify-between rounded-xl bg-[#121418] px-4 py-3 text-sm">
                        <span>{s.name} · <span className="text-[#9299A3]">{s.city}</span></span>
                        <span className="font-mono text-xs tabular-nums text-[#F5B95C]">
                          {s.source_type} · {s.freshness_status}
                        </span>
                      </div>
                    ))}
                  </section>
                )}

                {tab === 'merge' && (
                  <section className="space-y-2">
                    <QueryStatus
                      isLoading={mergeQueue.isLoading}
                      error={mergeQueue.error}
                      empty={mergeQueue.data?.length === 0}
                      emptyText="Merge queue empty (uncertain matches never auto-merge)"
                    />
                    {mergeQueue.data?.map((m) => (
                      <div key={m.id} className="rounded-xl bg-[#121418] p-4 text-sm">
                        <p className="font-medium text-[#F5F6F7]">{m.station_a_name} ↔ {m.station_b_name}</p>
                        <p className="mt-1 font-mono text-xs tabular-nums text-[#9299A3]">
                          {Math.round(m.distance_meters)} m apart · {m.status}
                        </p>
                      </div>
                    ))}
                  </section>
                )}

                {tab === 'operators' && (
                  <section className="space-y-2">
                    <QueryStatus
                      isLoading={operators.isLoading}
                      error={operators.error}
                      empty={operators.data?.length === 0}
                      emptyText="No operators registered"
                    />
                    {operators.data?.map((o) => (
                      <div key={o.id} className="flex items-center justify-between rounded-xl bg-[#121418] px-4 py-3 text-sm">
                        <span>{o.name} ({o.provider_key}){o.is_sandbox ? ' · Sandbox' : ''}</span>
                        <span className="font-mono text-xs tabular-nums text-[#8AE0A3]">
                          circuit={o.circuit_state ?? 'N/A'} · creds={o.has_credentials ? 'configured' : 'none'}
                        </span>
                      </div>
                    ))}
                  </section>
                )}

                {tab === 'vehicles' && (
                  <section className="space-y-2">
                    <QueryStatus
                      isLoading={vehicles.isLoading}
                      error={vehicles.error}
                      empty={vehicles.data?.length === 0}
                      emptyText="No vehicles in catalog"
                    />
                    {vehicles.data?.map((v) => (
                      <div key={v.id} className="flex items-center justify-between rounded-xl bg-[#121418] px-4 py-3 text-sm">
                        <span>{v.make} {v.model} — {v.variant}</span>
                        <span className="font-mono text-xs text-[#F5B95C]">{v.spec_status} · {v.source_type}</span>
                      </div>
                    ))}
                  </section>
                )}

                {tab === 'sync' && (
                  <section className="space-y-2">
                    <QueryStatus
                      isLoading={syncLogs.isLoading}
                      error={syncLogs.error}
                      empty={syncLogs.data?.length === 0}
                      emptyText="No sync runs logged yet"
                    />
                    {syncLogs.data?.map((l) => (
                      <div key={l.id} className="flex items-center justify-between rounded-xl bg-[#121418] px-4 py-3 text-sm">
                        <span>{l.provider_key} · {l.job_type}</span>
                        <span className="font-mono text-xs tabular-nums">
                          {l.status} ({l.records_processed}/{l.records_received})
                        </span>
                      </div>
                    ))}
                  </section>
                )}

                {tab === 'audit' && (
                  <section className="space-y-2">
                    <QueryStatus
                      isLoading={auditLogs.isLoading}
                      error={auditLogs.error}
                      empty={auditLogs.data?.length === 0}
                      emptyText="No audit entries recorded"
                    />
                    {auditLogs.data?.map((a) => (
                      <div key={a.id} className="flex items-center justify-between rounded-xl bg-[#121418] px-4 py-3 text-xs">
                        <span className="font-mono text-[#8AE0A3]">{a.action}</span>
                        <span className="font-mono tabular-nums text-[#9299A3]">{a.entity_type} · {a.created_at}</span>
                      </div>
                    ))}
                  </section>
                )}
              </AnimatedSectionPanel>
            </div>
          )}
        </div>
      </main>
    </div>
  );
}
