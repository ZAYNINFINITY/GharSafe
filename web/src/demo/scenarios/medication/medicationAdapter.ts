import type { DemoAdapter, DemoValidationResult } from '../../types';
import { validateDemoValues } from '../../validate';
import { validatePreviewGrid } from '../shared/previewGrid';
import { buildMedicationIllustrativeResult, type MedicationDemoValues } from './medicationIllustrative';

function crossFieldValidation(values: MedicationDemoValues): DemoValidationResult {
  const errors: Record<string, string> = {};
  const { t0, t1, h, C0, k, threshold, extraDoseTime, extraDeltaC } = values;

  const t0n = Number(t0);
  const t1n = Number(t1);
  const hn = Number(h);
  const c0n = Number(C0);
  const kn = Number(k);
  const refn = Number(threshold);

  if (Number.isFinite(t0n) && Number.isFinite(t1n) && Number.isFinite(hn)) {
    for (const err of validatePreviewGrid(t0n, t1n, hn)) {
      if (err.includes('End time')) errors.t1 = err;
      else errors.h = err;
    }
  }

  if (Number.isFinite(c0n) && c0n <= 0) errors.C0 = 'Initial concentration must be greater than 0.';
  if (Number.isFinite(kn) && kn < 0) errors.k = 'Elimination rate must be at least 0.';
  if (Number.isFinite(refn) && refn <= 0) errors.threshold = 'Reference concentration must be greater than 0.';

  const rawTime = extraDoseTime.trim();
  const rawJump = extraDeltaC.trim();
  const hasTime = rawTime !== '';
  const hasJump = rawJump !== '';

  if (hasTime !== hasJump) {
    const message = 'Provide both extra event time and extra event jump, or leave both blank.';
    errors.extraDoseTime = message;
    errors.extraDeltaC = message;
  } else if (hasTime && hasJump) {
    const eventTime = Number(rawTime);
    const eventJump = Number(rawJump);
    if (Number.isFinite(eventTime) && Number.isFinite(t0n) && Number.isFinite(t1n)) {
      if (!(eventTime > t0n && eventTime <= t1n)) {
        errors.extraDoseTime = 'Extra event time must be greater than start time and less than or equal to end time.';
      }
    }
    if (Number.isFinite(eventJump) && eventJump < 0) {
      errors.extraDeltaC = 'Extra event jump must be at least 0.';
    }
    // No grid-alignment check: the event is represented at its exact time.
  }

  return { ok: Object.keys(errors).length === 0, errors };
}

export const medicationDemoAdapter: DemoAdapter<MedicationDemoValues> = {
  id: 'medication-illustrative-demo',
  label: 'Medication illustrative demo',
  initialValues: {
    t0: '0',
    t1: '24',
    h: '2',
    direction: 'below',
    C0: '1.0',
    k: '0.1',
    threshold: '0.4',
    extraDoseTime: '8',
    extraDeltaC: '0.5',
  },
  fields: [
    { key: 't0', label: 'Start time', type: 'number', unit: 'h', required: true, step: 'any', hint: 'Illustrative simulation start.' },
    { key: 't1', label: 'End time', type: 'number', unit: 'h', required: true, step: 'any', hint: 'Must be greater than start time.' },
    { key: 'h', label: 'Preview step', type: 'number', unit: 'h', required: true, min: 0.000001, step: 'any', hint: 'Must divide the time span exactly.' },
    {
      key: 'direction',
      label: 'Comparison direction',
      type: 'select',
      required: true,
      options: [
        { value: 'below', label: 'At or below reference' },
        { value: 'above', label: 'At or above reference' },
      ],
      hint: 'Used only for sample comparison in this demo.',
    },
    { key: 'C0', label: 'Initial concentration after first dose', type: 'number', unit: 'mg/L', required: true, min: 0.000001, step: 'any' },
    { key: 'k', label: 'Elimination rate', type: 'number', unit: '1/h', required: true, min: 0, step: 'any' },
    { key: 'threshold', label: 'Reference concentration', type: 'number', unit: 'mg/L', required: true, min: 0.000001, step: 'any' },
    {
      key: 'extraDoseTime',
      label: 'Extra event time',
      type: 'number',
      unit: 'h',
      step: 'any',
      hint: 'Optional. Exact time; it does not need to align with the preview step.',
    },
    {
      key: 'extraDeltaC',
      label: 'Extra event jump',
      type: 'number',
      unit: 'mg/L',
      min: 0,
      step: 'any',
      hint: 'Optional. Direct concentration jump (ΔC), not an amount in mg.',
    },
  ],
  validate(values) {
    const base = validateDemoValues(this.fields, values);
    const cross = crossFieldValidation(values);
    return {
      ok: base.ok && cross.ok,
      errors: { ...base.errors, ...cross.errors },
    };
  },
  buildResult(values) {
    return buildMedicationIllustrativeResult(values);
  },
};

export type { MedicationDemoValues };
