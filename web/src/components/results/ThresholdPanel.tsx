import type { ThresholdBlock } from '../../contract/branded.generated';
import { fmtNum, fmtText, fmtBool } from './format';

export function ThresholdPanel({ threshold, title = 'Threshold & risk' }: { threshold: ThresholdBlock; title?: string }) {
  const t = threshold;
  const statusTone = t.firstRisk.status === 'initial' || t.firstRisk.status === 'found' || t.firstRisk.status === 'event_crossing'
    ? 'warn'
    : t.firstRisk.status === 'no_crossing' ? 'ok' : 'neutral';
  const statusLabel = t.firstRisk.status.replace('_', ' ');

  return (
    <div className="card card-pad">
      <div className="panel-head">
        <div>
          <h3>{title}</h3>
          <p className="small muted">Risk is reported by MATLAB. The browser does not compare values.</p>
        </div>
        <span className={`pill ${statusTone}`}>{statusLabel}</span>
      </div>
      <div className="grid-3" style={{ marginTop: 14 }}>
        <div className="metric">
          <div className="kpi-label">Threshold</div>
          <div className="kpi-value">{fmtNum(t.threshold)}</div>
          <div className="kpi-note">Direction: {fmtText(t.direction)}</div>
        </div>
        <div className="metric">
          <div className="kpi-label">Initial value (MATLAB)</div>
          <div className="kpi-value">{fmtNum(t.value0)}</div>
          <div className="kpi-note">Initial state: {fmtText(t.initial.state)} / risk: {fmtBool(t.initial.risk)}</div>
        </div>
        <div className="metric">
          <div className="kpi-label">First risk time</div>
          <div className="kpi-value">{fmtNum(t.firstRisk.time)}</div>
          <div className="kpi-note">Source: {fmtText(t.firstRisk.source)}</div>
        </div>
      </div>
      <div className="divider" style={{ margin: '14px 0' }} />
      <div className="grid-2">
        <div className="detail-block">
          <div className="prov-label">Future (continuous/event)</div>
          <div className="detail-line"><span>Status</span><span className="mono">{fmtText(t.future.status)}</span></div>
          <div className="detail-line"><span>t*</span><span className="mono">{fmtNum(t.future.tStar)}</span></div>
          <div className="detail-line"><span>Crossing</span><span className="mono">{fmtText(t.future.crossingDir)}</span></div>
          <div className="detail-line"><span>Source</span><span className="mono">{fmtText(t.future.source)}</span></div>
        </div>
        <div className="detail-block">
          <div className="prov-label">Root finding (continuous)</div>
          <div className="detail-line"><span>Bisection</span><span className="mono">{fmtText(t.future.continuous.bisection.status)} / iter {fmtNum(t.future.continuous.bisection.iterations)}</span></div>
          <div className="detail-line"><span>Newton</span><span className="mono">{fmtText(t.future.continuous.newton.status)} / iter {fmtNum(t.future.continuous.newton.iterations)}</span></div>
          <div className="detail-line"><span>Bracket</span><span className="mono">[{fmtNum(t.future.continuous.bracket[0])}, {fmtNum(t.future.continuous.bracket[1])}]</span></div>
          <div className="detail-line"><span>Residual</span><span className="mono">{fmtNum(t.future.continuous.residual)}</span></div>
        </div>
      </div>
      {t.future.event ? (
        <div className="detail-block" style={{ marginTop: 12 }}>
          <div className="prov-label">Event crossing</div>
          <div className="detail-line"><span>Status</span><span className="mono">{fmtText(t.future.event.status)}</span></div>
          <div className="detail-line"><span>Time</span><span className="mono">{fmtNum(t.future.event.time)}</span></div>
          <div className="detail-line"><span>Before → after</span><span className="mono">{fmtNum(t.future.event.before)} → {fmtNum(t.future.event.after)}</span></div>
        </div>
      ) : null}
    </div>
  );
}
