import React, { createContext, useContext, useEffect, useMemo, useState } from 'react';
import { ContractValidationError, parseResults } from '../contract/parseResults';
import type { LoadState } from './LoadState';

const Ctx = createContext<{ state: LoadState; reload: () => void } | null>(null);

export function ResultsProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<LoadState>({ status: 'loading' });
  const [tick, setTick] = useState(0);

  useEffect(() => {
    let cancelled = false;
    async function load() {
      setState({ status: 'loading' });
      try {
        const res = await fetch('/data/results.json', { cache: 'no-store' });
        if (res.status === 404) {
          if (!cancelled) setState({ status: 'missing', message: 'No MATLAB-generated results.json was found at web/public/data/results.json.' });
          return;
        }
        if (!res.ok) {
          if (!cancelled) setState({ status: 'network-error', message: `Could not load results.json (HTTP ${res.status}).` });
          return;
        }
        // Vite's SPA fallback serves index.html for unknown paths. A missing
        // results.json must read as "not exported yet", not as invalid JSON.
        const contentType = res.headers.get('content-type') ?? '';
        if (contentType.includes('text/html')) {
          if (!cancelled) setState({ status: 'missing', message: 'No MATLAB-generated results.json was found at web/public/data/results.json (the server returned the app page instead of a JSON file).' });
          return;
        }
        const text = await res.text();
        if (text.trimStart().startsWith('<')) {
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
          if (!cancelled) setState({ status: 'ready', data, source: '/data/results.json' });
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
        if (!cancelled) setState({ status: 'network-error', message: err instanceof Error ? err.message : 'Network error while loading results.json.' });
      }
    }
    load();
    return () => { cancelled = true; };
  }, [tick]);

  const value = useMemo(() => ({ state, reload: () => setTick((n) => n + 1) }), [state]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useResults() {
  const v = useContext(Ctx);
  if (!v) throw new Error('useResults must be used inside ResultsProvider');
  return v;
}
