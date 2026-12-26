import {
  CartesianGrid,
  Line,
  LineChart,
  ReferenceLine,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
  Legend,
} from 'recharts';
import type { Series, ContractNumber, EventCrossing } from '../../contract/branded.generated';
import { fmtNum } from './format';

type Props = {
  series: Series;
  xLabel: string;
  yLabel: string;
  threshold?: ContractNumber | null;
  title: string;
  event?: EventCrossing | null;
  crossingTime?: ContractNumber | null;
};

type Point = {
  t: number;
  exact?: number;
  euler?: number;
  heun?: number;
  rk4?: number;
};

function toNum(v: unknown): number | undefined {
  if (v === null || v === undefined) return undefined;
  return v as number;
}

export function SeriesChart({ series, xLabel, yLabel, threshold, title, event, crossingTime }: Props) {
  const data: Point[] = [];
  const count = series.t.length;
  for (let i = 0; i < count; i += 1) {
    data.push({
      t: series.t[i] as unknown as number,
      exact: toNum(series.exact[i]),
      euler: series.euler ? toNum(series.euler[i]) : undefined,
      heun: series.heun ? toNum(series.heun[i]) : undefined,
      rk4: series.rk4 ? toNum(series.rk4[i]) : undefined,
    });
  }

  if (event && event.time != null && event.after != null) {
    const index = data.findIndex(point => point.t === toNum(event.time));
    if (index !== -1 && data[index].exact === toNum(event.before)) {
      data.splice(index + 1, 0, { t: data[index].t, exact: toNum(event.after) });
    }
  }
  const hasEuler = Array.isArray(series.euler) && series.euler.length > 0;
  const hasHeun = Array.isArray(series.heun) && series.heun.length > 0;
  const hasRk4 = Array.isArray(series.rk4) && series.rk4.length > 0;

  return (
    <div className="card card-pad">
      <div className="chart-head">
        <div>
          <h3>{title}</h3>
          <p className="small muted">{event ? <>Dose event at {fmtNum(event.time)} · {fmtNum(event.before)} → {fmtNum(event.after)} (exact curve)</> : 'MATLAB solver samples'}</p>
        </div>
      </div>
      {(threshold != null || crossingTime != null) && (
        <p className="small chart-legend-note">
          {threshold != null && <span className="threshold-key">— — Threshold {fmtNum(threshold)} {yLabel.split('(')[1]?.replace(')', '') ?? ''}</span>}
          {crossingTime != null && event == null && <span className="crossing-key">│ First risk at {fmtNum(crossingTime)} {xLabel.split('(')[1]?.replace(')', '') ?? ''}</span>}
        </p>
      )}
      <div className="chart-wrap" aria-label={title} role="img">
        <ResponsiveContainer width="100%" height={320}>
          <LineChart data={data} margin={{ top: 10, right: 20, left: 8, bottom: 10 }}>
            <CartesianGrid stroke="#e4ece9" strokeDasharray="4 4" />
            <XAxis
              dataKey="t"
              type="number"
              domain={['dataMin', 'dataMax']}
              tickFormatter={(v) => fmtNum(v as number)}
              tick={{ fill: '#60716d', fontSize: 12 }}
              label={{ value: xLabel, position: 'insideBottom', offset: -2, fill: '#60716d', fontSize: 12 }}
            />
            <YAxis
              tickFormatter={(v) => fmtNum(v as number)}
              tick={{ fill: '#60716d', fontSize: 12 }}
              width={72}
              label={{ value: yLabel, angle: -90, position: 'insideLeft', fill: '#60716d', fontSize: 12 }}
            />
            <Tooltip
              formatter={(value: unknown, name: unknown) => [fmtNum(value as number), String(name ?? '')]}
              labelFormatter={(label) => `${xLabel}: ${fmtNum(label as number)}`}
              contentStyle={{ borderRadius: 8, borderColor: '#d7e3df', fontSize: 12 }}
            />
            <Legend wrapperStyle={{ fontSize: 12 }} />
            <Line type="linear" dataKey="exact" name="Exact" stroke="#1f6f62" strokeWidth={2.2} dot={false} connectNulls />
            {hasEuler ? <Line type="linear" dataKey="euler" name="Euler" stroke="#c98b2a" strokeWidth={1.5} dot={false} connectNulls /> : null}
            {hasHeun ? <Line type="linear" dataKey="heun" name="Heun" stroke="#5a7fb8" strokeWidth={1.5} dot={false} connectNulls /> : null}
            {hasRk4 ? <Line type="linear" dataKey="rk4" name="RK4" stroke="#7a5ea8" strokeWidth={1.5} dot={false} connectNulls /> : null}
            {threshold !== null && threshold !== undefined ? (
              <ReferenceLine y={threshold as unknown as number} stroke="#b54a3c" strokeDasharray="6 4" ifOverflow="extendDomain" />
            ) : null}
            {crossingTime != null && event == null ? (
              <ReferenceLine x={crossingTime as unknown as number} stroke="#b54a3c" strokeWidth={1.5} strokeDasharray="3 3" ifOverflow="extendDomain" />
            ) : null}
            {event?.time != null ? (
              <ReferenceLine x={event.time as unknown as number} stroke="#9b6b1f" strokeWidth={1.5} strokeDasharray="3 3" ifOverflow="extendDomain" />
            ) : null}
          </LineChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}
