import type { ReactNode } from 'react';

export function DemoBadge({ className = '' }: { className?: string }) {
  return (
    <span className={`demo-badge ${className}`.trim()} aria-label="Demo illustrative data">
      <span className="demo-badge-dot" aria-hidden="true" />
      DEMO / illustrative
    </span>
  );
}

export function DemoNotice({
  title = 'Illustrative demo only',
  children,
}: {
  title?: string;
  children?: ReactNode;
}) {
  return (
    <div className="demo-notice" role="status">
      <div className="demo-notice-head">
        <DemoBadge />
        <strong>{title}</strong>
      </div>
      <div className="demo-notice-body">
        {children ?? (
          <>
            Values shown here are for interface demonstration only. They are <strong>not</strong> MATLAB-generated,
            not validated by <code>results.json</code>, and must not be interpreted as genuine scenario output.
          </>
        )}
      </div>
    </div>
  );
}
