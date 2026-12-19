import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
  Legend,
} from 'recharts';
import type { DemoSeries } from './types';
import { DemoBadge } from './DemoBadge';

type Props = {
  title: string;
  xLabel: string;
  yLabel: string;
  series: DemoSeries[];
  note?: string;
};

// Recharts draws no line segment for one point, so show an explicit dot instead.
const SINGLE_POINT_DOT_RADIUS = 4;

/**
 * Demo chart. Renders pre-supplied illustrative points only.
 * No simulation, no ODE solving, no MATLAB claims.
 */
export function DemoChart({ title, xLabel, yLabel, series, note }: Props) {
  // Merge series by x value for a simple shared-x line chart.
  const byX = new Map<number, Record<string, number | null | number>>();
  for (const s of series) {
    for (const p of s.points) {
      const row = byX.get(p.x) ?? { x: p.x };
      row[s.id] = p.y;
      byX.set(p.x, row);
    }
  }
  const data = Array.from(byX.values()).sort((a, b) => (a.x as number) - (b.x as number));

  return (
    <div className="card card-pad demo-chart-card">
      <div className="chart-head demo-chart-head">
        <div>
          <h3>{title}</h3>
          <p className="small muted">{note ?? 'Illustrative demo values only — not MATLAB output.'}</p>
        </div>
        <DemoBadge />
      </div>
      <div className="chart-wrap" aria-label={`${title} (demo illustrative)`} role="img">
        <ResponsiveContainer width="100%" height={320}>
          <LineChart data={data} margin={{ top: 10, right: 20, left: 8, bottom: 10 }}>
            <CartesianGrid stroke="#e4ece9" strokeDasharray="4 4" />
            <XAxis
              dataKey="x"
              type="number"
              domain={['dataMin', 'dataMax']}
              tick={{ fill: '#60716d', fontSize: 12 }}
              label={{ value: xLabel, position: 'insideBottom', offset: -2, fill: '#60716d', fontSize: 12 }}
            />
            <YAxis
              tick={{ fill: '#60716d', fontSize: 12 }}
              width={72}
              label={{ value: yLabel, angle: -90, position: 'insideLeft', fill: '#60716d', fontSize: 12 }}
            />
            <Tooltip contentStyle={{ borderRadius: 8, borderColor: '#d7e3df', fontSize: 12 }} />
            <Legend wrapperStyle={{ fontSize: 12 }} />
            {series.map((s) => (
              <Line
                key={s.id}
                type="monotone"
                dataKey={s.id}
                name={s.label}
                stroke={s.color}
                strokeWidth={2}
                strokeDasharray={s.dashed ? '6 4' : undefined}
                dot={s.points.length === 1 ? { r: SINGLE_POINT_DOT_RADIUS } : false}
                connectNulls
              />
            ))}
          </LineChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}
