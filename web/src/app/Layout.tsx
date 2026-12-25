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

export function Layout() {
  const { state, sync } = useResults();
  const generatedAt = state.status === 'ready' ? state.data.meta.generatedAt : null;
  const synced = sync?.state === 'synced' && generatedAt !== null && sync.generatedAt === generatedAt;
  const syncLabel = synced ? 'MATLAB export synced' :
    sync?.state === 'waiting' ? 'Waiting for MATLAB export' :
    sync?.state === 'error' ? 'Sync failed — last valid snapshot' :
    sync ? 'Checking latest export' : 'Snapshot mode — no active watcher';
  const dataLabel =
    state.status === 'ready' ? 'Genuine MATLAB export loaded' :
    state.status === 'loading' ? 'Checking for export...' :
    state.status === 'missing' ? 'No genuine export found' :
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
          <p className="nav-label">Scenarios</p>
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
          <div><strong>Numerical engine</strong>MATLAB (source of truth)</div>
          <div style={{ marginTop: 10 }}><strong>Web layer</strong>Read-only presentation</div>
          <div style={{ marginTop: 10 }}>Demo previews are separate from MATLAB results.</div>
        </div>
      </aside>

      <div className="main">
        <header className="topbar">
          <p className="topbar-title">Environmental Safety Instrument</p>
          <div className="topbar-meta">
            <span className={`pill ${dataTone}`} aria-live="polite">{dataLabel}</span>
            <span className={`pill ${synced ? 'ok' : 'warn'}`} aria-live="polite">{syncLabel}</span>
            <span className="pill neutral">Contract: <span className="mono">v2.1</span></span>
          </div>
        </header>
        <main id="main-content" className="content" tabIndex={-1}>
          {generatedAt && <p className="footer-note" style={{ marginTop: 0 }}>
            MATLAB export: <time dateTime={generatedAt}>{new Date(generatedAt).toLocaleString()}</time>
            {sync?.lastSuccessAt && <> · Last imported: <time dateTime={sync.lastSuccessAt}>{new Date(sync.lastSuccessAt).toLocaleString()}</time></>}
          </p>}
          <Outlet />
          <footer className="footer-note">
            GharSafe is an academic MTH-307L numerical-computing project. MATLAB is the sole numerical engine; this web application presents
            MATLAB-generated results and does not replace MATLAB results with browser demo previews. Where genuine export data is unavailable, the interface states that clearly.
          </footer>
        </main>
      </div>
    </div>
  );
}
