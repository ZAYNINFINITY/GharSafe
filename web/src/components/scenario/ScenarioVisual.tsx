type ScenarioId = 'water' | 'medication' | 'co' | 'oil';

const titles = {
  water: 'The water beneath our home',
  medication: 'What happens after a dose?',
  co: 'A hazard we cannot see',
  oil: 'The oil is used again',
};

export function ScenarioVisual({ id }: { id: ScenarioId }) {
  return <figure className="scenario-film">
    <div className="scenario-film-heading">
      <div>
        <h3>{titles[id]}</h3>
        <p>Real-world situation → mathematical model → MATLAB methods</p>
      </div>
      <span className="pill neutral">30 seconds</span>
    </div>
    <video
      key={id}
      controls
      playsInline
      preload="metadata"
      poster={`/stories/${id}-poster.jpg`}
      aria-label={`${titles[id]} — 30-second captioned scenario film`}
    >
      <source src={`/stories/${id}.mp4`} type="video/mp4" />
      <p><a href={`/stories/${id}.mp4`}>Open the scenario film</a></p>
    </video>
    <figcaption>Silent, captioned explainer for live presentation. Illustrations are schematic; actual numerical values are shown in the MATLAB results below.</figcaption>
  </figure>;
}
