/**
 * Demo-only preview grid helper.
 * Validates time-step inputs and produces sample times for illustrative charts.
 * This is not the MATLAB uniformGrid and must not be used by genuine results.
 */

export const MAX_PREVIEW_STEPS = 500;
const GRID_TOL = 1e-9;

export function parseFiniteNumber(raw: string, label: string): number {
  const value = Number(raw.trim());
  if (!Number.isFinite(value)) {
    throw new Error(`${label} must be a valid number.`);
  }
  return value;
}

export function validatePreviewGrid(t0: number, t1: number, step: number): string[] {
  const errors: string[] = [];
  if (!(t1 > t0)) errors.push('End time must be greater than start time.');
  if (!(step > 0)) errors.push('Preview step must be greater than 0.');
  if (step > (t1 - t0)) errors.push('Preview step must be less than or equal to the time span.');
  if (errors.length > 0) return errors;

  const rawSteps = (t1 - t0) / step;
  const rounded = Math.round(rawSteps);
  if (Math.abs(rawSteps - rounded) > GRID_TOL) {
    errors.push('Preview step must divide the time span exactly (illustrative grid).');
    return errors;
  }
  if (rounded < 1) errors.push('Preview grid must contain at least one step.');
  if (rounded > MAX_PREVIEW_STEPS) {
    errors.push(`Preview grid has too many steps (${rounded}). Use a larger step (max ${MAX_PREVIEW_STEPS} steps).`);
  }
  return errors;
}

export function buildSampleTimes(t0: number, t1: number, step: number): number[] {
  const errors = validatePreviewGrid(t0, t1, step);
  if (errors.length > 0) throw new Error(errors[0]);

  const steps = Math.round((t1 - t0) / step);
  const times: number[] = [];
  for (let i = 0; i <= steps; i += 1) {
    const t = t0 + i * step;
    // Snap the final point to t1 to avoid floating-point drift.
    times.push(i === steps ? t1 : t);
  }
  return times;
}

export function formatPreviewNumber(value: number): string {
  if (!Number.isFinite(value)) return '—';
  const abs = Math.abs(value);
  if (abs !== 0 && (abs >= 10000 || abs < 0.001)) return value.toExponential(3);
  return value.toFixed(4).replace(/\.?0+$/, '');
}

export function formatTimeLabel(value: number): string {
  return formatPreviewNumber(value);
}
