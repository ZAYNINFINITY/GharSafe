type ScenarioId = 'water' | 'medication' | 'co' | 'oil';

const story = {
  water: { title: 'Tank balance & chlorine decay', text: 'Inflow and outflow change the stored water volume. Residual chlorine decreases with time in the model.', labels: ['Inflow', 'Tank storage', 'Outflow'] },
  medication: { title: 'Dose and elimination', text: 'A dose increases the modelled concentration, followed by elimination. The extra dose is a separate educational event.', labels: ['Dose', 'Concentration', 'Elimination'] },
  co: { title: 'Indoor source and ventilation', text: 'A source adds carbon monoxide; ventilation removes it. MATLAB models the balance and accumulated exposure.', labels: ['Source', 'Indoor air', 'Ventilation'] },
  oil: { title: 'Repeated heating', text: 'The illustrative quality index declines across heating cycles. MATLAB computes the model and cumulative change.', labels: ['Heating', 'Oil quality', 'Repeated cycles'] },
};

export function ScenarioVisual({ id }: { id: ScenarioId }) {
  const scene = story[id];
  return <figure className="scenario-visual">
    <div className={`visual-scene visual-${id}`} aria-hidden="true">
      <div className="visual-stage">
        <div className="visual-source"><span /><span /><span /></div>
        <div className="visual-vessel"><div className="visual-fill" /><i /><i /><i /></div>
        <div className="visual-outlet"><span /><span /><span /></div>
      </div>
      <div className="visual-labels">{scene.labels.map((label) => <span key={label}>{label}</span>)}</div>
    </div>
    <figcaption className="visual-caption">
      <h3>{scene.title}</h3>
      <p>{scene.text}</p>
      <p className="visual-note">Conceptual animation, not a scaled simulation. Numerical plots below use MATLAB output.</p>
    </figcaption>
  </figure>;
}
