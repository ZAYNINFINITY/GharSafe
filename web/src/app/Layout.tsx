import { useEffect } from 'react';
import { NavLink, Outlet, useLocation } from 'react-router-dom';
import { useResults } from '../data/ResultsContext';

const nav = [
  { to: '/', label: 'Overview', end: true },
  { to: '/water', label: 'Water' },
  { to: '/medication', label: 'Medication' },
  { to: '/co', label: 'Indoor CO' },
  { to: '/oil', label: 'Cooking oil' },
  { to: '/about', label: 'About' },
];

function stamp(value: string | null | undefined): string {
  if (!value) return '—';
  const d = new Date(value);
  return Number.isNaN(d.getTime()) ? '—' : d.toLocaleString();
}

export function Layout() {
  const {pathname} = useLocation();
  useEffect(() => {window.scrollTo({top:0,behavior:'instant'});}, [pathname]);
  const { state, sync } = useResults();
  const generatedAt = state.status === 'ready' ? state.data.meta.generatedAt : null;
  const synced = sync?.state === 'synced' && generatedAt !== null && sync.generatedAt === generatedAt;
  const stale = state.status === 'ready' && (
    (sync?.state === 'synced' && sync.generatedAt !== generatedAt) ||
    sync?.state === 'error'
  );

  const syncLabel = synced ? 'MATLAB synced' :
    sync?.state === 'error' ? 'Invalid export — last valid snapshot' :
    sync?.state === 'waiting' ? 'Waiting for MATLAB export' :
    stale ? 'Stale export — awaiting sync' :
    sync ? 'Syncing latest export' : 'MATLAB snapshot';
  const syncTone = synced ? 'ok' : sync?.state === 'waiting' ? 'warn' :
    sync?.state === 'error' || stale ? 'danger' : 'warn';

  return <div className="studio">
    <a className="skip-link" href="#main-content">Skip to content</a>
    <header className="mast"><div className="frame mast-inner">
      <NavLink to="/" className="wordmark"><svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true"><path d="M3 16 18 3l15 13v15H3Z" fill="#164c43"/><path d="M7 21h6l3-7 4 12 3-5h6" stroke="#ffdc9c" strokeWidth="2" strokeLinejoin="round"/></svg>GharSafe</NavLink>
      <nav aria-label="Main navigation">{nav.map(item=><NavLink key={item.to} to={item.to} end={item.end}>{item.label}</NavLink>)}</nav>
      <details key={pathname} className="connection"><summary><span className={'pill '+syncTone}>{syncLabel} ⌄</span></summary>
      <div className="connection-body"><strong>MATLAB export</strong><p>{stamp(generatedAt)}</p><strong>Imported</strong><p>{stamp(sync?.lastSuccessAt)}</p><strong>Watcher checked</strong><p>{stamp(sync?.checkedAt)}</p>{sync?.message || 'No active watcher detected.'}</div></details>
    </div></header>
    <main id="main-content" className="frame stage" tabIndex={-1}>
      <Outlet />
      <footer className="endnote"><span>GharSafe · MTH-307L</span><span>Academic simulation only. Illustrative values are not safety or dosing advice.</span></footer>
    </main></div>;
}
