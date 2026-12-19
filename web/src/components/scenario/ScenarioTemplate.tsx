import type { ReactNode } from 'react';
import { PageHeader } from '../layout/PageHeader';
import { DataState } from '../primitives/DataState';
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
  storySlot: string;
  /** Optional illustrative demo preview (Phase C). Must not contain genuine MATLAB results. */
  demoPreview?: ReactNode;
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
  const ready = state.status === 'ready' ? state.data : null;
  const scenario = ready ? ready.scenarios[cfg.id] : null;

  return (
    <div>
      <PageHeader eyebrow={cfg.eyebrow} title={cfg.title} intro={cfg.intro} />

      <div className="stack">
        <DataState state={state} />

        <Section title="1. Scenario context" subtitle="Real-world situation and why this matters.">
          <div className="card card-pad"><p>{cfg.context}</p></div>
        </Section>

        <Section title="2. Story & visual explanation" subtitle="Reserved for scenario animation/visual assets.">
          <div className="story-slot" data-story-slot={cfg.id}>
            <div className="slot-label">Animation / visual slot</div>
            <h3>{cfg.storySlot}</h3>
            <p>This area is intentionally reserved for the scenario storytelling asset. The web app provides the container and context; no fabricated numerical result is shown here.</p>
            <div className="slot-meta">
              <span className="pill neutral">Asset: pending</span>
              <span className="pill neutral">Owner: visual asset</span>
              <span className="pill neutral">Renderer: web app</span>
            </div>
          </div>
        </Section>

        <Section title="3. Hazard & mathematical model" subtitle="What can go wrong, and how the model represents it.">
          <div className="grid-2">
            <div className="card card-pad"><h3>Hazard</h3><p>{cfg.hazard}</p></div>
            <div className="card card-pad"><h3>Model</h3><p>{cfg.model}</p></div>
          </div>
        </Section>

        <Section title="4. Numerical method" subtitle="Course methods used by MATLAB for this scenario.">
          <div className="card card-pad"><p>{cfg.method}</p></div>
        </Section>

        {cfg.demoPreview ? (
          <Section
            title="4a. Interactive demo preview (illustrative)"
            subtitle="Interface preview only. Not MATLAB-generated and not validated by results.json."
          >
            {cfg.demoPreview}
          </Section>
        ) : null}

        <Section title="5. MATLAB results & visualizations" subtitle="Read-only presentation of MATLAB-generated output.">
          {!ready ? (
            <div className="card card-pad">
              <StatusBanner tone="warn" title="Results unavailable">
                Charts and tables will appear here when a genuine MATLAB-generated <code>results.json</code> is provided. The web app will not compute or invent values.
              </StatusBanner>
              <div className="grid-3" style={{ marginTop: 16 }}>
                <div className="card card-pad"><div className="kpi-label">Scenario status</div><div className="kpi-value">—</div><div className="kpi-note">Awaiting MATLAB export</div></div>
                <div className="card card-pad"><div className="kpi-label">Threshold / risk</div><div className="kpi-value">—</div><div className="kpi-note">No fabricated threshold</div></div>
                <div className="card card-pad"><div className="kpi-label">Numerical output</div><div className="kpi-value">—</div><div className="kpi-note">Table/chart placeholders only</div></div>
              </div>
            </div>
          ) : (
            <ScenarioResults id={cfg.id} data={ready} />
          )}
        </Section>

        <Section title="6. Risk interpretation & preventive guidance" subtitle="Plain-language meaning of the MATLAB result.">
          <div className="card card-pad">
            {!ready ? (
              <p className="muted">Risk interpretation will be shown after MATLAB results are loaded. No risk label is guessed in advance.</p>
            ) : (
              <p>{scenario?.interpretation || 'No interpretation was provided in the MATLAB export.'}</p>
            )}
          </div>
        </Section>

        <Section title="7. Assumptions & limitations" subtitle="Academic honesty: what the model simplifies.">
          <div className="grid-2">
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
        </Section>
      </div>
    </div>
  );
}
