import React, { createContext, useContext, useEffect, useMemo, useRef, useState } from 'react';
import { ContractValidationError, parseResults } from '../contract/parseResults';
import type { LoadState } from './LoadState';

export type SyncStatus = {
  state: 'synced' | 'waiting' | 'error';
  message: string;
  generatedAt: string | null;
  lastSuccessAt: string | null;
  checkedAt: string;
  sourcePath?: string;
};

const Ctx = createContext<{ state: LoadState; sync: SyncStatus | null; reload: () => void } | null>(null);

export function ResultsProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<LoadState>({ status: 'loading' });
  const [tick, setTick] = useState(0);
  const [sync, setSync] = useState<SyncStatus | null>(null);
  const lastText = useRef<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    let timer: ReturnType<typeof setTimeout>;
    const controller = new AbortController();
    async function load() {

      try {
        const res = await fetch('/data/results.json', { cache: 'no-store', signal: controller.signal });
        if (res.status === 404) {
          if (!cancelled) lastText.current = null;
          if (!cancelled) setState({ status: 'missing', message: 'No MATLAB-generated results.json was found at web/public/data/results.json.' });
          return;
        }
        if (!res.ok) {
          if (!cancelled) lastText.current = null;
          if (!cancelled) setState({ status: 'network-error', message: `Could not load results.json (HTTP ${res.status}).` });
          return;
        }
        // Vite's SPA fallback serves index.html for unknown paths. A missing
        // results.json must read as "not exported yet", not as invalid JSON.
        const contentType = res.headers.get('content-type') ?? '';
        if (contentType.includes('text/html')) {
          if (!cancelled) lastText.current = null;
          if (!cancelled) setState({ status: 'missing', message: 'No MATLAB-generated results.json was found at web/public/data/results.json (the server returned the app page instead of a JSON file).' });
          return;
        }
        const text = await res.text();
        if (cancelled) return;
        if (text === lastText.current) {
          // A previously rejected export was replaced by the last known valid one.
          if (state.status !== 'ready') {
            try {
              const restored = parseResults(JSON.parse(text));
              if (!cancelled) setState({ status: 'ready', data: restored, source: '/data/results.json' });
            } catch { /* keep current error state */ }
          }
          return;
        }
        lastText.current = null;
        if (text.trimStart().startsWith('<')) {
          if (!cancelled) lastText.current = null;
          if (!cancelled) setState({ status: 'missing', message: 'No MATLAB-generated results.json was found at web/public/data/results.json (the server returned HTML instead of JSON).' });
          return;
        }
        let json: unknown;
        try {
          json = JSON.parse(text);
        } catch {
          if (!cancelled) setState({ status: 'invalid', message: 'results.json is not valid JSON.', issues: ['JSON parse failed'] });
          return;
        }
        try {
          const data = parseResults(json);
          if (!cancelled) {
            lastText.current = text;
            setState({ status: 'ready', data, source: '/data/results.json' });
          }
        } catch (err) {
          const isContractError = err instanceof ContractValidationError;
          const issues = isContractError
            ? err.issues
            : [err instanceof Error ? err.message : 'Contract validation failed.'];
          const message =
            isContractError && err.kind === 'invariant'
              ? 'results.json violates the export invariants (series lengths, status consistency, or finite values).'
              : 'results.json does not match docs/schema.json (v2.1).';
          if (!cancelled) {
            setState({
              status: 'invalid',
              message,
              issues: issues.slice(0, 12),
            });
          }
        }
      } catch (err) {
        if (!cancelled) lastText.current = null;
          if (!cancelled) setState({ status: 'network-error', message: err instanceof Error ? err.message : 'Network error while loading results.json.' });
      }
    }
    async function readSyncStatus() {
      try {
        const res = await fetch('/data/sync-status.json', { cache: 'no-store', signal: controller.signal });
        if (!res.ok || !res.headers.get('content-type')?.includes('application/json')) {
          if (!cancelled) setSync(null);
          return;
        }
        const status: SyncStatus = await res.json();
        const age = Date.now() - Date.parse(status.checkedAt);
        if (!cancelled) setSync(Number.isFinite(age) && age >= -1000 && age < 8000 &&
          ['synced', 'waiting', 'error'].includes(status.state) ? status : null);
      } catch {
        if (!cancelled) setSync(null);
      }
    }
    async function poll() {
      await Promise.all([load(), readSyncStatus()]);
      if (!cancelled) timer = setTimeout(poll, 1500);
    }
    void poll();
    return () => { cancelled = true; controller.abort(); clearTimeout(timer); };
  }, [tick]);

  const value = useMemo(() => ({ state, sync, reload: () => setTick((n) => n + 1) }), [state, sync]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useResults() {
  const v = useContext(Ctx);
  if (!v) throw new Error('useResults must be used inside ResultsProvider');
  return v;
}
