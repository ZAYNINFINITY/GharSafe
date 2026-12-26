import type { DemoResult, DemoState } from './types';
import { DemoBadge, DemoNotice } from './DemoBadge';
import { DemoMetricCards } from './DemoMetricCards';
import { DemoChart } from './DemoChart';
import { DemoTableView } from './DemoTable';

function EmptyDemo() {
  return (
    <div className="demo-empty">
      <DemoNotice title="No demo preview yet">
        Enter values and select <strong>Preview demo</strong> to see an illustrative interface preview.
        This area will never show genuine MATLAB results unless the real MATLAB pipeline is wired in.
      </DemoNotice>
    </div>
  );
}

function DemoResultBody({ result }: { result: DemoResult }) {
  return (
    <div className="demo-result-body">
      <div className="demo-result-head card card-pad">
        <div className="demo-result-head-top">
          <div>
            <p className="eyebrow">Demo preview</p>
            <h3 className="demo-result-title">{result.headline}</h3>
          </div>
          <DemoBadge />
        </div>
        <p className="muted" style={{ margin: '8px 0 0' }}>{result.summary}</p>
      </div>

      {result.warning ? (
        <DemoNotice title="Model limitation">{result.warning}</DemoNotice>
      ) : null}

      <DemoMetricCards metrics={result.metrics} />

      {result.series.map((s) => (
        <DemoChart
          key={s.id}
          title={s.label}
          xLabel={s.xLabel ?? 'x'}
          yLabel={s.yLabel ?? 'value'}
          series={[s]}
        />
      ))}

      {result.tables.map((t) => (
        <DemoTableView key={t.id} table={t} />
      ))}

      {result.notes.length > 0 ? (
        <div className="card card-pad demo-notes">
          <h3>Demo notes (illustrative)</h3>
          <ul className="plain-list">
            {result.notes.map((n, i) => <li key={i}>{n}</li>)}
          </ul>
        </div>
      ) : null}
    </div>
  );
}

/**
 * Renders an illustrative demo result (or an honest empty state).
 * Always labels content as DEMO/illustrative. Never claims MATLAB origin.
 */
export function DemoResultsPanel({ state }: { state: DemoState }) {
  if (state.status !== 'ready' || !state.result) {
    return <EmptyDemo />;
  }
  return <DemoResultBody result={state.result} />;
}
