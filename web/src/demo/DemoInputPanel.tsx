import type { ReactNode } from 'react';
import type { DemoAdapter, DemoValues } from './types';
import { useDemoState } from './useDemoState';
import { DemoField } from './DemoField';
import { DemoNotice } from './DemoBadge';

type Props<TValues extends DemoValues> = {
  adapter: DemoAdapter<TValues>;
  title?: string;
  description?: string;
  submitLabel?: string;
  /** Optional extra content rendered below the fields (e.g. scenario-specific note). */
  children?: ReactNode;
  /**
   * Render prop called with the current demo state. Use this to place DemoResultsPanel.
   * Kept generic so Phase C can wire scenario adapters without changing this component.
   */
  renderResult?: (state: ReturnType<typeof useDemoState<TValues>>['state']) => ReactNode;
};

/**
 * Reusable demo input panel. Renders fields from a DemoAdapter, manages local state,
 * and shows validation errors. It never computes scientific values.
 */
export function DemoInputPanel<TValues extends DemoValues>({
  adapter,
  title = 'Try a demo scenario',
  description = 'Enter values to preview the interface. This demo does not run MATLAB and does not produce genuine results.',
  submitLabel = 'Preview demo',
  children,
  renderResult,
}: Props<TValues>) {
  const { state, fields, setValue, touch, submit, reset } = useDemoState(adapter);

  return (
    <div className="demo-panel card">
      <div className="card-pad">
        <div className="demo-panel-head">
          <div>
            <p className="eyebrow">Interactive demo</p>
            <h3 className="demo-panel-title">{title}</h3>
            <p className="demo-panel-desc">{description}</p>
          </div>
        </div>

        <DemoNotice />

        <div className="demo-fields">
          {fields.map((field) => (
            <DemoField
              key={field.key}
              field={field}
              value={state.values[field.key] ?? ''}
              error={state.errors[field.key]}
              touched={state.touched[field.key]}
              onChange={(v) => setValue(field.key as keyof TValues & string, v)}
              onBlur={() => touch(field.key as keyof TValues & string)}
            />
          ))}
        </div>

        {children}

        {state.status === 'invalid' ? (
          <div className="demo-form-error" role="alert">
            Please fix the highlighted fields before previewing the demo.
          </div>
        ) : null}

        <div className="demo-actions">
          <button type="button" className="btn-primary" onClick={submit}>
            {submitLabel}
          </button>
          <button type="button" className="btn-secondary" onClick={reset}>
            Reset
          </button>
          <span className="demo-actions-note muted small">No MATLAB run. No genuine result.</span>
        </div>
      </div>

      {renderResult ? <div className="demo-result-slot">{renderResult(state)}</div> : null}
    </div>
  );
}
