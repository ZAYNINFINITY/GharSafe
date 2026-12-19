import { PageHeader } from '../components/layout/PageHeader';
import { DataState } from '../components/primitives/DataState';
import { useResults } from '../data/ResultsContext';

const scenarios = [
  { id: 'water', name: 'Water safety', owner: 'Zain', focus: 'Volume + chlorine submodels' },
  { id: 'medication', name: 'Medication', owner: 'Zain', focus: 'Bolus elimination / dose event' },
  { id: 'co', name: 'Indoor CO', owner: 'Fazeel', focus: 'Constant-source accumulation' },
  { id: 'oil', name: 'Cooking oil', owner: 'Fazeel', focus: 'Quality / contamination model' },
] as const;

export function DashboardPage() {
  const { state } = useResults();
  const data = state.status === 'ready' ? state.data : null;
  const meta = data?.meta;

  return (
    <div>
      <PageHeader
        eyebrow="Overview"
        title="Household safety, explained with numbers"
        intro="GharSafe turns MATLAB numerical methods into clear, scenario-based safety insights. This dashboard is a presentation layer: every numerical value comes from MATLAB-generated results.json."
      />

      <div className="stack">
        <DataState state={state} />

        <section className="section">
          <div className="section-head"><div><h2>Provenance</h2><p>Where the numbers come from (no hidden computation).</p></div></div>
          <div className="card card-pad">
            <div className="provenance">
              <div className="prov-item"><div className="prov-label">Source</div><div className="prov-value">{data ? <>MATLAB export (<span className="mono">results.json</span>)</> : 'No export loaded'}</div></div>
              <div className="prov-item"><div className="prov-label">Generated at</div><div className="prov-value mono">{meta?.generatedAt ?? '—'}</div></div>
              <div className="prov-item"><div className="prov-label">MATLAB version</div><div className="prov-value mono">{meta?.matlabVersion ?? '—'}</div></div>
              <div className="prov-item"><div className="prov-label">Schema</div><div className="prov-value mono">{meta?.schemaVersion ?? 'v2.1 (expected)'}</div></div>
            </div>
            <div className="divider" style={{ margin: '14px 0' }} />
            <p className="small muted" style={{ margin: 0 }}>
              <strong>Disclaimer:</strong> {meta?.disclaimer ?? 'Awaiting MATLAB-generated metadata. This interface will not display fabricated numerical results.'}
            </p>
          </div>
        </section>

        <section className="section">
          <div className="section-head"><div><h2>Scenario status</h2><p>Four household models. Numerical outputs appear only when MATLAB exports them.</p></div></div>
          <div className="grid-4">
            {scenarios.map((s) => {
              const status = data?.scenarios[s.id].status ?? 'not loaded';
              return (
                <div className="card card-pad" key={s.id}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8, alignItems: 'flex-start' }}>
                    <h3 style={{ margin: 0 }}>{s.name}</h3>
                    <span className={`pill ${status === 'actual' ? 'ok' : status === 'sample' ? 'warn' : 'neutral'}`}>{status}</span>
                  </div>
                  <p style={{ marginTop: 8 }}>{s.focus}</p>
                  <div className="kpi-note" style={{ marginTop: 12 }}>Owner: {s.owner}</div>
                </div>
              );
            })}
          </div>
        </section>

        <section className="section">
          <div className="section-head"><div><h2>What this dashboard will show</h2><p>Presentation-only views, wired to the MATLAB data contract.</p></div></div>
          <div className="grid-3">
            <div className="card card-pad"><h3>Risk summaries</h3><p>Threshold direction, initial state, and first-risk timing — displayed from MATLAB output, never inferred by the browser.</p></div>
            <div className="card card-pad"><h3>Method comparison</h3><p>Euler / Heun / RK4 and Trapezoidal / Simpson results side by side, with MATLAB-computed error metrics.</p></div>
            <div className="card card-pad"><h3>Visual explanation</h3><p>Scenario stories and charts that make the numerical result understandable for a non-specialist reader.</p></div>
          </div>
        </section>
      </div>
    </div>
  );
}
