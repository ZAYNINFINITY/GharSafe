import { NavLink, Outlet } from 'react-router-dom';
import { useResults } from '../data/ResultsContext';

const nav = [
  { to: '/', label: 'Overview', end: true },
  { to: '/water', label: 'Water Safety' },
  { to: '/medication', label: 'Medication' },
  { to: '/co', label: 'Indoor CO' },
  { to: '/oil', label: 'Cooking Oil' },
  { to: '/about', label: 'About & Provenance' },
];

function stamp(value: string | null | undefined): string {
  if (!value) return '—';
  const d = new Date(value);
  return Number.isNaN(d.getTime()) ? '—' : d.toLocaleString();
}

export function Layout() {
  const { state, sync } = useResults();
  const generatedAt = state.status === 'ready' ? state.data.meta.generatedAt : null;
  const synced = sync?.state === 'synced' && generatedAt !== null && sync.generatedAt === generatedAt;
  const stale = state.status === 'ready' && (
    (sync?.state === 'synced' && sync.generatedAt !== generatedAt) ||
    sync?.state === 'error'
  );

  const syncLabel = synced ? 'MATLAB export synced' :
    sync?.state === 'error' ? 'Invalid export — last valid snapshot' :
    sync?.state === 'waiting' ? 'Waiting for MATLAB export' :
    stale ? 'Stale export — awaiting sync' :
    sync ? 'Syncing latest export' : 'Snapshot mode — no active watcher';
  const syncTone = synced ? 'ok' : sync?.state === 'waiting' ? 'warn' :
    sync?.state === 'error' || stale ? 'danger' : 'warn';

  const dataLabel =
    state.status === 'ready'
      ? (state.data.meta.simulated ? 'MATLAB export · illustrative parameters' : 'MATLAB export loaded')
      : state.status === 'loading' ? 'Checking for export...' :
      state.status === 'missing' ? 'No MATLAB export found' :
      state.status === 'invalid' ? 'Export failed validation' : 'Export load error';
  const dataTone =
    state.status === 'ready' ? 'ok' :
    state.status === 'loading' ? 'neutral' :
    state.status === 'missing' ? 'warn' : 'danger';

  return (
    <div className="shell">
      <a className="skip-link" href="#main-content">Skip to content</a>
      <aside className="sidebar">
        <div className="brand">
          <div className="brand-mark" aria-hidden="true">G</div>
          <div>
            <div className="brand-name">GharSafe</div>
            <span className="brand-sub">Household safety / numerical analysis</span>
          </div>
        </div>
        <div className="nav-group">
          <p className="nav-label">Scenarios &amp; cases</p>
          <nav className="nav-links" aria-label="Main navigation">
            {nav.map((item) => (
              <NavLink key={item.to} to={item.to} end={item.end} className={({ isActive }) => `nav-link${isActive ? ' active' : ''}`}>
                <span className="nav-dot" aria-hidden="true" />
                <span>{item.label}</span>
              </NavLink>
            ))}
          </nav>
        </div>
        <div className="nav-foot">
          <div><strong>Numerical engine</strong><br />MATLAB (source of truth)</div>
          <div style={{ marginTop: 10 }}><strong>Web layer</strong><br />Read-only presentation</div>
          <div style={{ marginTop: 10 }}>No browser-side numerical computation.</div>
        </div>
      </aside>

      <div className="main">
        <header className="topbar">
          <p className="topbar-title">Numerical simulation dashboard</p>
          <div className="topbar-meta">
            <span className={`pill ${dataTone}`} aria-live="polite">{dataLabel}</span>
            <span className={`pill ${syncTone}`} aria-live="polite">{syncLabel}</span>
            <span className="pill neutral">Contract: <span className="mono">v2.1</span></span>
          </div>
        </header>
        <main id="main-content" className="content" tabIndex={-1}>
          {(generatedAt || sync) && (
            <details className="sync-details"><summary>Export &amp; synchronization details</summary><div className="sync-strip" aria-label="MATLAB synchronization status">
              <div><span className="sync-key">MATLAB export</span><time dateTime={generatedAt ?? undefined}>{stamp(generatedAt)}</time></div>
              <div><span className="sync-key">Imported</span><time dateTime={sync?.lastSuccessAt ?? undefined}>{stamp(sync?.lastSuccessAt)}</time></div>
              <div><span className="sync-key">Watcher checked</span><time dateTime={sync?.checkedAt ?? undefined}>{stamp(sync?.checkedAt)}</time></div>
              {sync?.message && <div><span className="sync-key">Status</span>{sync.message}</div>}
            </div></details>
          )}
          <Outlet />
          <footer className="footer-note">
            GharSafe is an academic MTH-307L numerical-computing project. MATLAB is the sole numerical engine; this web application only presents
            validated MATLAB-generated results and performs no numerical computation in the browser. Where export data is unavailable, the interface states that clearly.
          </footer>
        </main>
      </div>
    </div>
  );
}
