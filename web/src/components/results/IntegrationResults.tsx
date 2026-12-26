import type { IntegrationScenario } from '../../contract/branded.generated';
import { SeriesChart } from './SeriesChart';
import { ErrorTable } from './ErrorTable';
import { ThresholdPanel } from './ThresholdPanel';
import { fmtNum, fmtBool } from './format';

export function IntegrationResults({ scenario, yName }: { scenario: IntegrationScenario; yName: string }) {
  return (
    <div className="stack">
      <div className="card card-pad">
        <div className="panel-head">
          <div>
            <h3>{scenario.name} (MATLAB export)</h3>
            <p className="small muted">{scenario.model}</p>
          </div>
          <span className={`pill ${scenario.status === 'actual' ? 'ok' : scenario.status === 'sample' ? 'warn' : 'neutral'}`}>{scenario.status}</span>
        </div>
        <div className="grid-4" style={{ marginTop: 14 }}>
          <div className="metric"><div className="kpi-label">h (requested)</div><div className="kpi-value">{fmtNum(scenario.grid.hRequested)}</div></div>
          <div className="metric"><div className="kpi-label">h (effective)</div><div className="kpi-value">{fmtNum(scenario.grid.hEffective)}</div></div>
          <div className="metric"><div className="kpi-label">Steps</div><div className="kpi-value">{fmtNum(scenario.grid.steps)}</div></div>
          <div className="metric"><div className="kpi-label">Units</div><div className="kpi-value" style={{ fontSize: '1.02rem', fontFamily: 'var(--sans)' }}>State: {scenario.units.state} · Time: {scenario.units.time}</div></div>
        </div>
      </div>

      <SeriesChart
        series={scenario.series}
        xLabel={`Time (${scenario.units.time})`}
        yLabel={`${yName} (${scenario.units.state})`}
        threshold={scenario.threshold.threshold}
        crossingTime={scenario.threshold.firstRisk.time}
        title={`${yName} — reference curve`}
      />

      <div className="grid-2">
        <ThresholdPanel threshold={scenario.threshold} title="Threshold & risk" />
        <div className="card card-pad">
          <h3>Integration (MATLAB)</h3>
          <p className="small muted" style={{ marginBottom: 12 }}>Numerical integration results exported by MATLAB. No browser integration.</p>
          <div className="table-wrap">
            <table>
              <tbody>
                <tr><th>Exact / reference integral</th><td className="num">{fmtNum(scenario.integration.exact)}</td></tr>
                <tr><th>Trapezoidal value</th><td className="num">{fmtNum(scenario.integration.trapezoidal.value)}</td></tr>
                <tr><th>Trapezoidal intervals</th><td className="num">{fmtNum(scenario.integration.trapezoidal.nIntervals)}</td></tr>
                <tr><th>Simpson value</th><td className="num">{fmtNum(scenario.integration.simpson.value)}</td></tr>
                <tr><th>Simpson intervals</th><td className="num">{fmtNum(scenario.integration.simpson.nIntervals)}</td></tr>
                <tr><th>Simpson adjusted</th><td>{fmtBool(scenario.integration.simpson.adjusted)}</td></tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <ErrorTable integration={scenario.errors} title="Integration error summary" />
    </div>
  );
}
