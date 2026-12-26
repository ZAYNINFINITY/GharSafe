import type { DemoAdapter, DemoValidationResult } from '../../types';
import { validateDemoValues } from '../../validate';
import { buildSampleTimes, parseFiniteNumber, validatePreviewGrid } from '../shared/previewGrid';
import { buildWaterIllustrativeResult, type WaterDemoValues } from './waterIllustrative';

function crossFieldValidation(values: WaterDemoValues): DemoValidationResult {
  const errors: Record<string, string> = {};
  const { t0, t1, h, R0, Rthreshold, k } = values;

  const t0n = Number(t0);
  const t1n = Number(t1);
  const hn = Number(h);
  const r0n = Number(R0);
  const rRefn = Number(Rthreshold);
  const kn = Number(k);

  if (Number.isFinite(t0n) && Number.isFinite(t1n) && Number.isFinite(hn)) {
    for (const err of validatePreviewGrid(t0n, t1n, hn)) {
      if (err.includes('End time')) errors.t1 = err;
      else errors.h = err;
    }
    // Ensure the preview grid is actually buildable (defensive).
    if (Object.keys(errors).length === 0) {
      try {
        buildSampleTimes(t0n, t1n, hn);
      } catch (e) {
        errors.h = e instanceof Error ? e.message : 'Invalid preview grid.';
      }
    }
  }

  if (Number.isFinite(r0n) && r0n <= 0) errors.R0 = 'Initial free chlorine must be greater than 0.';
  if (Number.isFinite(rRefn) && rRefn <= 0) errors.Rthreshold = 'Chlorine reference must be greater than 0.';
  if (Number.isFinite(kn) && kn < 0) errors.k = 'Chlorine decay rate must be at least 0.';

  return { ok: Object.keys(errors).length === 0, errors };
}

export const waterDemoAdapter: DemoAdapter<WaterDemoValues> = {
  id: 'water-illustrative-demo',
  label: 'Water illustrative demo',
  initialValues: {
    t0: '0',
    t1: '24',
    h: '2',
    direction: 'below',
    V0: '100',
    Qin: '2',
    Qout: '5',
    Vthreshold: '40',
    R0: '1.2',
    k: '0.08',
    Rthreshold: '0.5',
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
    { key: 'V0', label: 'Initial tank volume', type: 'number', unit: 'L', required: true, min: 0, step: 'any' },
    { key: 'Qin', label: 'Inflow rate', type: 'number', unit: 'L/h', required: true, min: 0, step: 'any' },
    { key: 'Qout', label: 'Outflow rate', type: 'number', unit: 'L/h', required: true, min: 0, step: 'any' },
    { key: 'Vthreshold', label: 'Volume reference', type: 'number', unit: 'L', required: true, min: 0, step: 'any' },
    { key: 'R0', label: 'Initial free chlorine', type: 'number', unit: 'mg/L', required: true, min: 0.000001, step: 'any' },
    { key: 'k', label: 'Chlorine decay rate', type: 'number', unit: '1/h', required: true, min: 0, step: 'any' },
    { key: 'Rthreshold', label: 'Chlorine reference', type: 'number', unit: 'mg/L', required: true, min: 0.000001, step: 'any' },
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
    // Defensive: adapter should only be called with valid values.
    // Parse to surface any programming mistake clearly during development.
    parseFiniteNumber(values.t0, 'Start time');
    return buildWaterIllustrativeResult(values);
  },
};

export type { WaterDemoValues };
