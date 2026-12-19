import type { DemoFieldSpec } from './types';

type Props = {
  field: DemoFieldSpec;
  value: string;
  error?: string;
  touched?: boolean;
  onChange: (value: string) => void;
  onBlur: () => void;
};

export function DemoField({ field, value, error, touched, onChange, onBlur }: Props) {
  const id = `demo-field-${field.key}`;
  const hintId = `${id}-hint`;
  const errId = `${id}-err`;
  const showError = Boolean(touched && error);
  const describedBy = [field.hint ? hintId : null, showError ? errId : null].filter(Boolean).join(' ') || undefined;

  return (
    <div className={`demo-field ${showError ? 'has-error' : ''}`}>
      <label className="demo-label" htmlFor={id}>
        <span>{field.label}</span>
        {field.unit ? <span className="demo-unit">{field.unit}</span> : null}
      </label>

      {field.type === 'select' ? (
        <select
          id={id}
          className="demo-input"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          onBlur={onBlur}
          aria-invalid={showError || undefined}
          aria-describedby={describedBy}
        >
          <option value="">{field.placeholder ?? 'Select…'}</option>
          {(field.options ?? []).map((opt) => (
            <option key={opt.value} value={opt.value}>{opt.label}</option>
          ))}
        </select>
      ) : (
        <input
          id={id}
          className="demo-input"
          type={field.type === 'number' ? 'number' : 'text'}
          inputMode={field.type === 'number' ? 'decimal' : undefined}
          value={value}
          onChange={(e) => onChange(e.target.value)}
          onBlur={onBlur}
          placeholder={field.placeholder}
          min={field.min}
          max={field.max}
          step={field.step}
          aria-invalid={showError || undefined}
          aria-describedby={describedBy}
        />
      )}

      {field.hint ? <div id={hintId} className="demo-hint">{field.hint}</div> : null}
      {showError ? <div id={errId} className="demo-error" role="alert">{error}</div> : null}
    </div>
  );
}
