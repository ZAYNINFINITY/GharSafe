import { PageHeader } from '../components/layout/PageHeader';
import { useResults } from '../data/ResultsContext';

export function AboutPage() {
  const { state } = useResults();
  const meta = state.status === 'ready' ? state.data.meta : null;
  return (
    <div>
      <PageHeader eyebrow="About" title="Provenance & method" intro="How GharSafe produces and displays results. MATLAB computes; the web app presents." />
      <div className="stack">
        <div className="card card-pad">
          <h3>Data contract</h3>
          <p>All numerical outputs originate from MATLAB and are exported as <code>results.json</code> following <code>docs/schema.json</code> (v2.1) and <code>docs/contract.md</code>. The browser validates the file (Ajv + formats) and displays it read-only. It never solves ODEs, integrates, root-finds, or fabricates values.</p>
        </div>
        <div className="card card-pad">
          <h3>Current export metadata</h3>
          <div className="table-wrap">
            <table><tbody>
              <tr><th>Project</th><td>{meta?.project ?? '—'}</td></tr>
              <tr><th>Schema</th><td className="mono">{meta?.schemaVersion ?? '—'}</td></tr>
              <tr><th>Generated at</th><td className="mono">{meta?.generatedAt ?? '—'}</td></tr>
              <tr><th>MATLAB</th><td className="mono">{meta?.matlabVersion ?? '—'}</td></tr>
              <tr><th>Simulated flag</th><td className="mono">{meta ? String(meta.simulated) : '—'}</td></tr>
              <tr><th>Disclaimer</th><td>{meta?.disclaimer ?? 'No MATLAB export loaded.'}</td></tr>
            </tbody></table>
          </div>
        </div>
        <div className="card card-pad">
          <h3>Team</h3>
          <p>Zain Ul Abideen — Water & Medication (Euler/Heun/RK4, root finding, error analysis). Fazeel Ahmad Alvi — CO & Oil (Trapezoidal/Simpson, root finding, error analysis). Shared: integration, testing, export, web, report, viva.</p>
        </div>
      </div>
    </div>
  );
}
