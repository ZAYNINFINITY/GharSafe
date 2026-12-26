import type { OdeErrors, IntegrationErrors, ErrorSummary } from '../../contract/branded.generated';
import { fmtNum, fmtCount } from './format';

type Row = { label: string; summary: ErrorSummary };

function rowsFromOde(errors: OdeErrors): Row[] {
  return [
    { label: 'Euler', summary: errors.euler },
    { label: 'Heun (RK2)', summary: errors.heun },
    { label: 'RK4', summary: errors.rk4 },
  ];
}

function rowsFromIntegration(errors: IntegrationErrors): Row[] {
  return [
    { label: 'Trapezoidal', summary: errors.trapezoidal },
    { label: 'Simpson 1/3', summary: errors.simpson },
  ];
}

export function ErrorTable({ ode, integration, title }: { ode?: OdeErrors; integration?: IntegrationErrors; title: string }) {
  const rows = ode ? rowsFromOde(ode) : integration ? rowsFromIntegration(integration) : [];
  return (
    <div className="card card-pad">
      <h3>{title}</h3>
      <p className="small muted" style={{ marginBottom: 12 }}>MATLAB-computed error summary. Values shown as exported (NaN shown as —).</p>
      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Method</th>
              <th>Max abs error</th>
              <th>Max rel error</th>
              <th>RMS error</th>
              <th>Final abs error</th>
              <th>Zero-ref count</th>
              <th>Points</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr><td colSpan={7} className="empty-cell">No error summary available.</td></tr>
            ) : rows.map((row) => (
              <tr key={row.label}>
                <td>{row.label}</td>
                <td className="num">{fmtNum(row.summary.maxAbsErr)}</td>
                <td className="num">{fmtNum(row.summary.maxRelErr)}</td>
                <td className="num">{fmtNum(row.summary.rmsErr)}</td>
                <td className="num">{fmtNum(row.summary.finalAbsErr)}</td>
                <td className="num">{fmtCount(row.summary.zeroRefCount as unknown as number)}</td>
                <td className="num">{fmtCount(row.summary.nPoints as unknown as number)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
