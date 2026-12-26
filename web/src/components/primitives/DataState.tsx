import type { LoadState } from '../../data/LoadState';
import { StatusBanner } from './StatusBanner';

export function DataState({ state }: { state: LoadState }) {
  if(state.status==='loading')return <p role="status">Loading MATLAB results…</p>;
  if(state.status==='missing')return <StatusBanner tone="warn" title="Waiting for MATLAB">Run a scenario and check that MATLAB Drive is syncing.</StatusBanner>;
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
