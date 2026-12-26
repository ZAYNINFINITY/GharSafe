import { useState } from 'react';
import { ScenarioFilm } from './ScenarioFilm';
import { PageHeader } from '../layout/PageHeader';
import { DataState } from '../primitives/DataState';
import { DisclaimerNote } from '../primitives/DisclaimerNote';
import { StatusBanner } from '../primitives/StatusBanner';
import { useResults } from '../../data/ResultsContext';
import { ScenarioResults } from '../results/ScenarioResults';

export type ScenarioConfig = {
  id: 'water' | 'medication' | 'co' | 'oil';
  eyebrow: string;
  title: string;
  intro: string;
  context: string;
  hazard: string;
  model: string;
  method: string;
};

function Section({ title, subtitle, children }: { title: string; subtitle?: string; children: React.ReactNode }) {
  return (
    <section className="section">
      <div className="section-head">
        <div>
          <h2>{title}</h2>
          {subtitle ? <p>{subtitle}</p> : null}
        </div>
      </div>
      {children}
    </section>
  );
}

export function ScenarioTemplate({ cfg }: { cfg: ScenarioConfig }) {
  const { state } = useResults();
  const [tab, setTab] = useState<'results' | 'model' | 'notes'>('results');
  const ready = state.status === 'ready' ? state.data : null;
  const scenario = ready ? ready.scenarios[cfg.id] : null;

  return (
    <div>
      <PageHeader eyebrow="Numerical simulation" title={cfg.title} intro={cfg.intro} />

      <div className="stack">
        <DataState state={state} />
        <ScenarioFilm key={cfg.id} id={cfg.id} />
        <div className="view-tabs" aria-label="Scenario view">
          {([['results', 'Simulation results'], ['model', 'Model & methods'], ['notes', 'Assumptions & limitations']] as const).map(([key, label]) => (
            <button type="button" key={key} aria-pressed={tab === key} className={tab === key ? 'selected' : ''} onClick={() => setTab(key)}>{label}</button>
          ))}
        </div>

        {tab === 'model' && <Section title="Model and numerical method" subtitle="Governing equation, household context and the MATLAB algorithms applied to it.">
          <div className="grid-2">
            <div className="card card-pad">
              <h3>Model</h3>
              <p className="case-model mono">{cfg.model}</p>
              <p style={{ marginTop: 10 }}>{cfg.context}</p>
            </div>
            <div className="card card-pad">
              <h3>Method and threshold</h3>
              <p>{cfg.method}</p>
              <p style={{ marginTop: 10 }}>{cfg.hazard}</p>
            </div>
          </div>
        </Section>}

        {tab === 'results' && <Section title="MATLAB results" subtitle="Read-only presentation of validated MATLAB-generated values, curves and error comparisons.">
          {!ready ? (
            <div className="card card-pad">
              <StatusBanner tone="warn" title="Results unavailable">
                Charts and tables will appear here when a genuine MATLAB-generated <code>results.json</code> is provided. The web app will not compute or invent values.
              </StatusBanner>
            </div>
          ) : (
            <ScenarioResults id={cfg.id} data={ready} />
          )}
        </Section>}

        {tab === 'notes' && <Section title="Interpretation, assumptions and limitations">
          <div className="card card-pad">
            <h3>Risk interpretation</h3>
            {!ready ? (
              <p className="muted">Risk interpretation will be shown after MATLAB results are loaded. No risk label is guessed in advance.</p>
            ) : (
              <p>{scenario?.interpretation || 'No interpretation was provided in the MATLAB export.'}</p>
            )}
          </div>
          <div className="grid-2" style={{ marginTop: 20 }}>
            <div className="card card-pad">
              <h3>Assumptions</h3>
              {ready && Array.isArray(scenario?.assumptions) && scenario.assumptions.length ? (
                <ul className="plain-list">{scenario.assumptions.map((a: string, i: number) => <li key={i}>{a}</li>)}</ul>
              ) : <p className="muted" style={{ marginTop: 8 }}>No assumptions loaded (awaiting MATLAB export / not provided).</p>}
            </div>
            <div className="card card-pad">
              <h3>Limitations</h3>
              {ready && Array.isArray(scenario?.limitations) && scenario.limitations.length ? (
                <ul className="plain-list">{scenario.limitations.map((a: string, i: number) => <li key={i}>{a}</li>)}</ul>
              ) : <p className="muted" style={{ marginTop: 8 }}>No limitations loaded (awaiting MATLAB export / not provided).</p>}
            </div>
          </div>
        </Section>}
        <DisclaimerNote
          text={ready
            ? ready.meta.disclaimer
            : 'GharSafe is an academic numerical-computing simulation with illustrative parameters; it is not for real-world safety, medical, or engineering decisions.'}
        />
      </div>
    </div>
  );
}
