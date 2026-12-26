import type { DemoTable } from './types';

export function DemoTableView({ table }: { table: DemoTable }) {
  return (
    <div className="card card-pad demo-table-card">
      <div className="chart-head">
        <div>
          <h3>{table.title}</h3>
          {table.note ? <p className="small muted">{table.note}</p> : null}
        </div>
      </div>
      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              {table.columns.map((c) => <th key={c.key}>{c.header}</th>)}
            </tr>
          </thead>
          <tbody>
            {table.rows.length === 0 ? (
              <tr><td colSpan={table.columns.length} className="muted">No demo rows.</td></tr>
            ) : table.rows.map((row, i) => (
              <tr key={i}>
                {table.columns.map((c) => <td key={c.key}>{row[c.key] ?? '—'}</td>)}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
