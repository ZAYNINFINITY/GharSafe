import type { ThresholdBlock } from '../contract/branded.generated';
import { Link } from 'react-router-dom';
import { PageHeader } from '../components/layout/PageHeader';
import { DataState } from '../components/primitives/DataState';
import { useResults } from '../data/ResultsContext';
import { fmtNum } from '../components/results/format';

type CaseCard = {
  route: string;
  name: string;
  model: string;
  threshold: ThresholdBlock;
  timeUnit: string;
  stateUnit: string;
};

export function DashboardPage() {
  const { state } = useResults();
  const data = state.status === 'ready' ? state.data : null;
  const s = data?.scenarios;
  const cards: CaseCard[] = s ? [
    { route: '/water', name: 'Tank volume', model: s.water.submodels.volume.model,
      threshold: s.water.submodels.volume.threshold,
      timeUnit: s.water.submodels.volume.units.time, stateUnit: s.water.submodels.volume.units.state },
    { route: '/water', name: 'Residual chlorine', model: s.water.submodels.chlorine.model,
      threshold: s.water.submodels.chlorine.threshold,
      timeUnit: s.water.submodels.chlorine.units.time, stateUnit: s.water.submodels.chlorine.units.state },
    { route: '/medication', name: 'Normal dose', model: 'dC/dt = -kC',
      threshold: s.medication.runs.normal.threshold,
      timeUnit: s.medication.units.time, stateUnit: s.medication.units.concentration },
    { route: '/medication', name: 'Extra dose', model: 'dC/dt = -kC + dose event',
      threshold: s.medication.runs.extraDose.threshold,
      timeUnit: s.medication.units.time, stateUnit: s.medication.units.concentration },
    { route: '/co', name: 'Indoor CO', model: s.co.model,
      threshold: s.co.threshold, timeUnit: s.co.units.time, stateUnit: s.co.units.state },
    { route: '/oil', name: 'Cooking oil', model: s.oil.model,
      threshold: s.oil.threshold, timeUnit: s.oil.units.time, stateUnit: s.oil.units.state },
  ] : [];

  return (
    <div className="stack">
      <PageHeader
        eyebrow="GharSafe · MATLAB numerical engine"
        title="Six household simulation cases, one validated MATLAB export"
        intro="Four scenarios cover water, medication, indoor carbon monoxide and cooking oil. Each card shows the governing model from the MATLAB export and the first time the trajectory reaches its illustrative threshold."
      />
      <DataState state={state} />
      {data && (
        <div className="card card-pad method-strip">
          <div>
            <span className="kpi-label">Numerical methods</span>
            <p>Euler · Heun (RK2) · RK4 · Bisection · Newton-Raphson · Trapezoidal · Simpson 1/3</p>
          </div>
          <div>
            <span className="kpi-label">Export provenance</span>
            <p className="mono small">{data.meta.generatedBy} · {data.meta.matlabVersion} · schema {data.meta.schemaVersion}</p>
          </div>
        </div>
      )}
      <div className="grid-3">
        {cards.map(({ route, name, model, threshold: t, timeUnit, stateUnit }) => (
          <Link key={name} className="card card-pad run-link" to={route}>
            <span className="case-name">{name}</span>
            <span className="case-model mono">{model}</span>
            <div className="kpi-value">
              {t.firstRisk.time == null
                ? t.firstRisk.status.replace(/_/g, ' ')
                : <>{fmtNum(t.firstRisk.time)} {timeUnit}</>}
            </div>
            <div className="small muted">
              {t.firstRisk.source === 'event' ? 'Dose event · ' : ''}Risk {t.direction} {fmtNum(t.threshold)} {stateUnit}
            </div>
            <strong>View curves &amp; numerical comparison →</strong>
          </Link>
        ))}
      </div>
    </div>
  );
}
