import { useSearchParams } from 'react-router-dom';
import type { MedicationScenario, MedicationRun } from '../../contract/branded.generated';
import { SeriesChart } from './SeriesChart';
import { ErrorTable } from './ErrorTable';
import { ThresholdPanel } from './ThresholdPanel';
import { fmtNum } from './format';

function RunBlock({ title, run, units }: { title: string; run: MedicationRun; units: MedicationScenario['units'] }) {
  return (
    <div className="stack">
      <SeriesChart
        series={run.series}
        event={run.threshold.future.event}
        xLabel={`Time (${units.time})`}
        yLabel={`Concentration (${units.concentration})`}
        threshold={run.threshold.threshold}
        crossingTime={run.threshold.firstRisk.time}
        title={`${title} — concentration over time`}
      />

      <div className="grid-2">
        <ThresholdPanel threshold={run.threshold} title={`${title} threshold`} />
        <ErrorTable ode={run.errors} title={`${title} error summary`} />
      </div>

      <div className="card card-pad">
        <h3>{title} dose events</h3>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Time</th>
                <th>Amount (mg)</th>
                <th>ΔC</th>
                <th>Merged count</th>
                <th>Source indices</th>
              </tr>
            </thead>
            <tbody>
              {run.doses.length === 0 ? (
                <tr><td colSpan={5} className="empty-cell">No dose events exported.</td></tr>
              ) : run.doses.map((dose, i) => (
                <tr key={`${String(dose.time)}-${i}`}>
                  <td className="num">{fmtNum(dose.time)}</td>
                  <td className="num">{fmtNum(dose.amountMg)}</td>
                  <td className="num">{fmtNum(dose.deltaC)}</td>
                  <td className="num">{fmtNum(dose.mergedCount)}</td>
                  <td className="mono">{dose.sourceIndices.length ? dose.sourceIndices.map((n) => fmtNum(n)).join(', ') : '—'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      <div className="card card-pad">
        <h3>{title} segments</h3>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>t0</th>
                <th>t1</th>
                <th>h (segment)</th>
                <th>X start</th>
                <th>X end</th>
              </tr>
            </thead>
            <tbody>
              {run.segments.length === 0 ? (
                <tr><td colSpan={5} className="empty-cell">No segments exported.</td></tr>
              ) : run.segments.map((seg, i) => (
                <tr key={`${String(seg.t0)}-${i}`}>
                  <td className="num">{fmtNum(seg.t0)}</td>
                  <td className="num">{fmtNum(seg.t1)}</td>
                  <td className="num">{fmtNum(seg.hSeg)}</td>
                  <td className="num">{fmtNum(seg.Xstart)}</td>
                  <td className="num">{fmtNum(seg.Xend)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}

export function MedicationResults({ scenario }: { scenario: MedicationScenario }) {
  const [params, setParams] = useSearchParams();
  const second = params.get('case') === 'extra';
  const setSecond = (value: boolean) => setParams(value ? { case: 'extra' } : {}, { replace: true });
  return (
    <div className="stack">
      <div className="view-tabs" aria-label="Simulation case">
        <button type="button" aria-pressed={!second} className={!second ? 'selected' : ''} onClick={() => setSecond(false)}>Normal dose</button>
        <button type="button" aria-pressed={second} className={second ? 'selected' : ''} onClick={() => setSecond(true)}>Extra dose</button>
      </div>
      {second ? <RunBlock title="Extra-dose run" run={scenario.runs.extraDose} units={scenario.units} /> : <RunBlock title="Normal run" run={scenario.runs.normal} units={scenario.units} />}
      <div className="card card-pad">
        <h3>Dose conversion</h3>
        <p className="small muted">{scenario.doseConversionNote}</p>
      </div>
    </div>
  );
}
