import type { NullableNumber } from '../../contract/branded.generated';

export function fmtNum(value: NullableNumber | number | undefined | null): string {
  if (value === null || value === undefined) return '—';
  const n = value as unknown as number;
  if (!Number.isFinite(n)) return '—';
  const abs = Math.abs(n);
  // Display formatting only. No model/math computation on contract values.
  if (abs !== 0 && (abs >= 10000 || abs < 0.001)) {
    return n.toExponential(4);
  }
  return new Intl.NumberFormat('en-US', { maximumFractionDigits: 6 }).format(n);
}

export function fmtCount(value: number | undefined | null): string {
  if (value === undefined || value === null) return '—';
  return new Intl.NumberFormat('en-US', { maximumFractionDigits: 0 }).format(value as unknown as number);
}

export function fmtText(value: string | null | undefined): string {
  if (value === null || value === undefined || value === '') return '—';
  return value;
}

export function fmtBool(value: boolean | null | undefined): string {
  if (value === null || value === undefined) return '—';
  return value ? 'Yes' : 'No';
}
