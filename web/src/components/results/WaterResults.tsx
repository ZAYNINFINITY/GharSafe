import { useSearchParams } from 'react-router-dom';
import type { WaterScenario } from '../../contract/branded.generated';
import { SeriesChart } from './SeriesChart';
import { ErrorTable } from './ErrorTable';
import { ThresholdPanel } from './ThresholdPanel';
import { fmtNum } from './format';

function Submodel({ title, block }: { title: string; block: WaterScenario['submodels']['volume'] }) {
  return (
    <div className="stack">
      <div className="card card-pad">
        <div className="panel-head">
          <div>
            <h3>{title}</h3>
            <p className="small muted">{block.model}</p>
          </div>
          <span className="pill neutral">State: {block.units.state} · Time: {block.units.time}</span>
        </div>
        <div className="grid-4" style={{ marginTop: 14 }}>
          <div className="metric"><div className="kpi-label">h (requested)</div><div className="kpi-value">{fmtNum(block.grid.hRequested)}</div></div>
          <div className="metric"><div className="kpi-label">h (effective)</div><div className="kpi-value">{fmtNum(block.grid.hEffective)}</div></div>
          <div className="metric"><div className="kpi-label">Steps</div><div className="kpi-value">{fmtNum(block.grid.steps)}</div></div>
          <div className="metric"><div className="kpi-label">Direction</div><div className="kpi-value" style={{ fontSize: '1.05rem', fontFamily: 'var(--sans)' }}>{block.direction}</div></div>
        </div>
      </div>

      <SeriesChart
        series={block.series}
        xLabel={`Time (${block.units.time})`}
        yLabel={`${title} (${block.units.state})`}
        threshold={block.threshold.threshold}
        crossingTime={block.threshold.firstRisk.time}
        title={`${title} — numerical vs exact`}
      />

      <div className="grid-2">
        <ThresholdPanel threshold={block.threshold} title={`${title} threshold`} />
        <ErrorTable ode={block.errors} title={`${title} error summary`} />
      </div>

      {block.stepStudy.length > 0 && <div className="card card-pad">
        <h3>{title} step study</h3>
        <p className="small muted" style={{ marginBottom: 12 }}>MATLAB-exported step-size study. No browser recalculation.</p>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>h</th>
                <th>Euler error</th>
                <th>Heun error</th>
                <th>RK4 error</th>
              </tr>
            </thead>
            <tbody>
              {block.stepStudy.length === 0 ? (
                <tr><td colSpan={4} className="empty-cell">No step-study rows exported.</td></tr>
              ) : block.stepStudy.map((row, i) => (
                <tr key={`${String(row.h)}-${i}`}>
                  <td className="num">{fmtNum(row.h)}</td>
                  <td className="num">{fmtNum(row.eulerErr)}</td>
                  <td className="num">{fmtNum(row.heunErr)}</td>
                  <td className="num">{fmtNum(row.rk4Err)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>}

      {(block.assumptions.length > 0 || block.limitations.length > 0 || block.interpretation) ? (
        <div className="grid-2">
          <div className="card card-pad">
            <h3>Submodel notes</h3>
            <p className="small muted" style={{ marginBottom: 8 }}>Interpretation</p>
            <p>{block.interpretation || '—'}</p>
          </div>
          <div className="card card-pad">
            <h3>Assumptions / limitations</h3>
            {block.assumptions.length > 0 ? <ul className="plain-list">{block.assumptions.map((a, i) => <li key={`a-${i}`}>{a}</li>)}</ul> : <p className="muted">No submodel assumptions exported.</p>}
            {block.limitations.length > 0 ? <ul className="plain-list" style={{ marginTop: 8 }}>{block.limitations.map((a, i) => <li key={`l-${i}`}>{a}</li>)}</ul> : null}
          </div>
        </div>
      ) : null}
    </div>
  );
}

export function WaterResults({ scenario }: { scenario: WaterScenario }) {
  const [params, setParams] = useSearchParams();
  const second = params.get('case') === 'chlorine';
  const setSecond = (value: boolean) => setParams(value ? { case: 'chlorine' } : {}, { replace: true });
  return (
    <div className="stack">
      <div className="view-tabs" aria-label="Simulation case">
        <button type="button" aria-pressed={!second} className={!second ? 'selected' : ''} onClick={() => setSecond(false)}>Tank volume</button>
        <button type="button" aria-pressed={second} className={second ? 'selected' : ''} onClick={() => setSecond(true)}>Chlorine decay</button>
      </div>
      {second ? <Submodel title="Chlorine" block={scenario.submodels.chlorine} /> : <Submodel title="Volume" block={scenario.submodels.volume} />}
    </div>
  );
}
