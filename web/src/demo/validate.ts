import type { DemoFieldSpec, DemoValidationResult, DemoValues } from './types';

/**
 * Generic, non-scientific input validation for demo controls.
 * It validates shape/presence/range of user-entered values only.
 * It does NOT perform scenario math or produce scientific outputs.
 */
export function validateDemoValues(
  fields: DemoFieldSpec[],
  values: DemoValues,
): DemoValidationResult {
  const errors: Record<string, string> = {};

  for (const field of fields) {
    const raw = values[field.key] ?? '';
    const value = raw.trim();

    if (field.required && value === '') {
      errors[field.key] = `${field.label} is required.`;
      continue;
    }
    if (value === '') continue;

    if (field.type === 'number') {
      const num = Number(value);
      if (!Number.isFinite(num)) {
        errors[field.key] = `${field.label} must be a valid number.`;
        continue;
      }
      if (field.min !== undefined && num < field.min) {
        errors[field.key] = `${field.label} must be at least ${field.min}.`;
        continue;
      }
      if (field.max !== undefined && num > field.max) {
        errors[field.key] = `${field.label} must be at most ${field.max}.`;
        continue;
      }
    }

    if (field.type === 'select' && field.options && field.options.length > 0) {
      const allowed = field.options.some((o) => o.value === value);
      if (!allowed) {
        errors[field.key] = `${field.label} must be a listed option.`;
      }
    }
  }

  return { ok: Object.keys(errors).length === 0, errors };
}

export function getDemoDefaultValues(fields: DemoFieldSpec[]): DemoValues {
  const out: DemoValues = {};
  for (const field of fields) out[field.key] = '';
  return out;
}
