import { useMemo, useState } from 'react';
import type { DemoAdapter, DemoState, DemoValues } from './types';
import { getDemoDefaultValues, validateDemoValues } from './validate';

/**
 * Shared demo state hook.
 *
 * Owns form values, touched/validation state, and an illustrative result slot.
 * It does NOT call MATLAB, does NOT read results.json, and does NOT compute
 * scientific scenario values. Scenario-specific demo adapters are plugged in later (Phase C).
 */
export function useDemoState<TValues extends DemoValues = DemoValues>(
  adapter: DemoAdapter<TValues>,
): {
  state: DemoState<TValues>;
  fields: DemoAdapter<TValues>['fields'];
  setValue: (key: keyof TValues & string, value: string) => void;
  touch: (key: keyof TValues & string) => void;
  validate: () => boolean;
  submit: () => boolean;
  reset: () => void;
  /** Sets an illustrative prebuilt result (from a demo adapter), never genuine MATLAB output. */
  setIllustrativeResult: (result: DemoState<TValues>['result']) => void;
} {
  const initial = useMemo(() => {
    // Adapter-provided defaults take precedence; unspecified fields default to empty string.
    const base = getDemoDefaultValues(adapter.fields) as TValues;
    return { ...base, ...adapter.initialValues };
  }, [adapter]);

  const [values, setValues] = useState<TValues>(initial);
  const [touched, setTouched] = useState<Record<string, boolean>>({});
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [status, setStatus] = useState<DemoState<TValues>['status']>('idle');
  const [result, setResult] = useState<DemoState<TValues>['result']>(null);

  const setValue = (key: keyof TValues & string, value: string) => {
    setValues((prev) => ({ ...prev, [key]: value }));
    // Clear field error as the user edits; full validation runs on submit/validate.
    setErrors((prev) => {
      if (!prev[key]) return prev;
      const next = { ...prev };
      delete next[key];
      return next;
    });
    // An illustrative preview belongs to the values that produced it. Editing any input
    // invalidates that preview; otherwise an old result could be shown beside new inputs.
    if (status === 'ready') {
      setResult(null);
      setStatus('idle');
    } else if (status === 'invalid') {
      setStatus('idle');
    }
  };

  const touch = (key: keyof TValues & string) => {
    setTouched((prev) => (prev[key] ? prev : { ...prev, [key]: true }));
  };

  const runValidation = (): boolean => {
    const fieldResult = validateDemoValues(adapter.fields, values);
    const adapterResult = adapter.validate(values);
    const merged: Record<string, string> = { ...fieldResult.errors, ...adapterResult.errors };
    setErrors(merged);
    const ok = Object.keys(merged).length === 0;
    // Validation alone must not resurrect a stale preview or hide a current one.
    setStatus((prev) => {
      if (!ok) return 'invalid';
      return prev === 'invalid' ? 'idle' : prev;
    });
    return ok;
  };

  const submit = (): boolean => {
    // mark all fields touched so errors are visible
    const allTouched: Record<string, boolean> = {};
    for (const f of adapter.fields) allTouched[f.key] = true;
    setTouched(allTouched);
    const ok = runValidation();

    if (!ok) {
      // A previous preview must never remain in state after a failed submission.
      setResult(null);
      setStatus('invalid');
      return false;
    }

    if (adapter.buildResult) {
      // Adapter-produced result is illustrative demo data only.
      setResult(adapter.buildResult(values));
    } else {
      // No builder wired (Phase B): valid inputs, but no illustrative result produced.
      setResult(null);
    }
    setStatus('ready');
    return true;
  };

  const reset = () => {
    setValues(initial);
    setTouched({});
    setErrors({});
    setStatus('idle');
    setResult(null);
  };

  const setIllustrativeResult = (next: DemoState<TValues>['result']) => {
    setResult(next);
    setStatus(next ? 'ready' : 'idle');
  };

  return {
    state: { values, errors, touched, status, result },
    fields: adapter.fields,
    setValue,
    touch,
    validate: runValidation,
    submit,
    reset,
    setIllustrativeResult,
  };
}
