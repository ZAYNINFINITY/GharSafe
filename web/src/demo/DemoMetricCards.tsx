import type { DemoMetric } from './types';

function toneClass(tone: DemoMetric['tone']): string {
  switch (tone) {
    case 'ok': return 'pill ok';
    case 'warn': return 'pill warn';
    case 'danger': return 'pill danger';
    case 'info': return 'pill neutral';
    default: return 'pill neutral';
  }
}

export function DemoMetricCards({ metrics }: { metrics: DemoMetric[] }) {
  if (!metrics.length) return null;
  return (
    <div className="demo-metrics">
      {metrics.map((m) => (
        <div key={m.id} className="card card-pad demo-metric">
          <div className="demo-metric-top">
            <div className="kpi-label">{m.label}</div>
            {m.tone ? <span className={toneClass(m.tone)}>{m.tone}</span> : null}
          </div>
          <div className="kpi-value">{m.value}</div>
          {m.note ? <div className="kpi-note">{m.note}</div> : null}
        </div>
      ))}
    </div>
  );
}
