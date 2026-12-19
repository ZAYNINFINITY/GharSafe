type Tone = 'info' | 'warn' | 'danger';

export function StatusBanner({ tone = 'info', title, children }: { tone?: Tone; title: string; children?: React.ReactNode }) {
  return (
    <div className={`status-banner ${tone} reveal reveal-delay-1`} role={tone === 'danger' ? 'alert' : 'status'}>
      <strong>{title}</strong>
      {children ? <div style={{ marginTop: 8 }}>{children}</div> : null}
    </div>
  );
}
