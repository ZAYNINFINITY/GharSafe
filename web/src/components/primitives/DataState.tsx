import type { LoadState } from '../../data/LoadState';
import { StatusBanner } from './StatusBanner';

export function DataState({ state }: { state: LoadState }) {
  if (state.status === 'loading') {
    return (
      <StatusBanner tone="info" title="Checking for genuine MATLAB export">
        Looking for <code>web/public/data/results.json</code>. This interface only displays validated MATLAB-generated results.
      </StatusBanner>
    );
  }
  if (state.status === 'missing') {
    return (
      <StatusBanner tone="warn" title="No genuine MATLAB results are loaded">
        {state.message}
        <div style={{ marginTop: 10 }}>
          The interface is in an honest unavailable state — no numerical values are fabricated, estimated, or substituted.
        </div>
        <div style={{ marginTop: 10 }} className="small muted">
          Genuine path: MATLAB scenario computation <span aria-hidden="true">→</span> <code>exportResults.m</code> <span aria-hidden="true">→</span> <code>results.json</code> <span aria-hidden="true">→</span> schema validation <span aria-hidden="true">→</span> read-only display.
        </div>
      </StatusBanner>
    );
  }
  if (state.status === 'invalid') {
    return (
      <StatusBanner tone="danger" title="results.json failed contract validation">
        {state.message}
        <div style={{ marginTop: 8 }} className="small muted">The file was not displayed. Fix the export before presenting results.</div>
        <ul style={{ margin: '10px 0 0 18px', padding: 0 }}>
          {state.issues.map((it) => (
            <li key={it} style={{ marginBottom: 4 }}><code>{it}</code></li>
          ))}
        </ul>
      </StatusBanner>
    );
  }
  if (state.status === 'network-error') {
    return <StatusBanner tone="danger" title="Could not load results.json">{state.message}</StatusBanner>;
  }
  return null;
}
