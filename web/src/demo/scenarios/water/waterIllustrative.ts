import type { DemoMetric, DemoResult, DemoSeries, DemoTable } from '../../types';
import { buildSampleTimes, formatPreviewNumber, formatTimeLabel, parseFiniteNumber, validatePreviewGrid } from '../shared/previewGrid';

export type WaterDemoValues = {
  t0: string;
  t1: string;
  h: string;
  direction: string;
  V0: string;
  Qin: string;
  Qout: string;
  Vthreshold: string;
  R0: string;
  k: string;
  Rthreshold: string;
};

type ComparisonDirection = 'below' | 'above';

const VOLUME_COLOR = '#1f6f62';
const CHLORINE_COLOR = '#2f6ea8';

function isMatch(value: number, reference: number, comparison: ComparisonDirection): boolean {
  return comparison === 'below' ? value <= reference : value >= reference;
}

function comparisonLabel(comparison: ComparisonDirection): string {
  return comparison === 'below' ? 'At or below reference' : 'At or above reference';
}

function parseDirection(raw: string): ComparisonDirection {
  if (raw === 'below' || raw === 'above') return raw;
  throw new Error('Comparison direction must be a listed option.');
}

function firstMatchingSample(samples: Array<{ t: number; value: number }>, reference: number, comparison: ComparisonDirection): string {
  const match = samples.find((s) => isMatch(s.value, reference, comparison));
  if (!match) return `No matching sample (${comparisonLabel(comparison).toLowerCase()})`;
  return `t = ${formatTimeLabel(match.t)} h`;
}

function buildCheckpointTable(
  id: string,
  title: string,
  samples: Array<{ t: number; value: number }>,
  reference: number,
  comparison: ComparisonDirection,
  unit: string,
): DemoTable {
  return {
    id,
    title,
    note: `Illustrative preview samples only. Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(reference)} ${unit}.`,
    columns: [
      { key: 'time', header: 'Time (h)' },
      { key: 'value', header: `Preview value (${unit})` },
      { key: 'match', header: 'Comparison met?' },
    ],
    rows: samples.map((s) => ({
      time: formatTimeLabel(s.t),
      value: formatPreviewNumber(s.value),
      match: isMatch(s.value, reference, comparison) ? 'Yes' : 'No',
    })),
  };
}

export function buildWaterIllustrativeResult(values: WaterDemoValues): DemoResult {
  const t0 = parseFiniteNumber(values.t0, 'Start time');
  const t1 = parseFiniteNumber(values.t1, 'End time');
  const h = parseFiniteNumber(values.h, 'Preview step');
  const comparison = parseDirection(values.direction);
  const initialVolume = parseFiniteNumber(values.V0, 'Initial tank volume');
  const inflowRate = parseFiniteNumber(values.Qin, 'Inflow rate');
  const outflowRate = parseFiniteNumber(values.Qout, 'Outflow rate');
  const volumeReference = parseFiniteNumber(values.Vthreshold, 'Volume reference');
  const initialChlorine = parseFiniteNumber(values.R0, 'Initial free chlorine');
  const decayRate = parseFiniteNumber(values.k, 'Chlorine decay rate');
  const chlorineReference = parseFiniteNumber(values.Rthreshold, 'Chlorine reference');

  const gridErrors = validatePreviewGrid(t0, t1, h);
  if (gridErrors.length > 0) throw new Error(gridErrors[0]);

  const times = buildSampleTimes(t0, t1, h);
  const netRate = inflowRate - outflowRate;

  const volumeSamples = times.map((t) => ({
    t,
    value: initialVolume + netRate * (t - t0),
  }));
  const chlorineSamples = times.map((t) => ({
    t,
    value: initialChlorine * Math.exp(-decayRate * (t - t0)),
  }));

  const volumeEnd = volumeSamples[volumeSamples.length - 1]?.value ?? initialVolume;
  const chlorineEnd = chlorineSamples[chlorineSamples.length - 1]?.value ?? initialChlorine;
  const hasNegativeVolume = volumeSamples.some((s) => s.value < 0);

  const metrics: DemoMetric[] = [
    { id: 'v0', label: 'V(t0)', value: `${formatPreviewNumber(initialVolume)} L`, note: 'Illustrative start value' },
    { id: 'vend', label: 'V(tEnd)', value: `${formatPreviewNumber(volumeEnd)} L`, note: 'Illustrative end value from linear model' },
    { id: 'net-rate', label: 'Net rate (Qin - Qout)', value: `${formatPreviewNumber(netRate)} L/h`, note: 'Constant illustrative rate' },
    {
      id: 'v-first-match',
      label: 'First matching volume sample',
      value: firstMatchingSample(volumeSamples, volumeReference, comparison),
      note: `Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(volumeReference)} L`,
    },
    { id: 'r0', label: 'R(t0)', value: `${formatPreviewNumber(initialChlorine)} mg/L`, note: 'Illustrative start value' },
    { id: 'rend', label: 'R(tEnd)', value: `${formatPreviewNumber(chlorineEnd)} mg/L`, note: 'Illustrative end value from closed-form decay' },
    {
      id: 'r-first-match',
      label: 'First matching chlorine sample',
      value: firstMatchingSample(chlorineSamples, chlorineReference, comparison),
      note: `Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(chlorineReference)} mg/L`,
    },
  ];

  const series: DemoSeries[] = [
    {
      id: 'water-volume-demo',
      label: 'Tank volume (illustrative)',
      color: VOLUME_COLOR,
      xLabel: 'Time (h)',
      yLabel: 'Volume (L)',
      points: volumeSamples.map((s) => ({ x: s.t, y: s.value })),
    },
    {
      id: 'water-chlorine-demo',
      label: 'Free chlorine (illustrative)',
      color: CHLORINE_COLOR,
      xLabel: 'Time (h)',
      yLabel: 'Free chlorine (mg/L)',
      points: chlorineSamples.map((s) => ({ x: s.t, y: s.value })),
    },
  ];

  const tables: DemoTable[] = [
    buildCheckpointTable('water-volume-table', 'Volume checkpoints (illustrative)', volumeSamples, volumeReference, comparison, 'L'),
    buildCheckpointTable('water-chlorine-table', 'Chlorine checkpoints (illustrative)', chlorineSamples, chlorineReference, comparison, 'mg/L'),
  ];

  return {
    mode: 'demo',
    headline: 'Water — illustrative closed-form preview',
    summary:
      'Illustrative preview using simple closed-form equations for tank volume and chlorine decay. This is not MATLAB output, not a solver comparison, and not a contract threshold result.',
    metrics,
    series,
    tables,
    warning: hasNegativeVolume
      ? 'The illustrative linear volume model produced negative volumes at one or more preview samples. Negative volume is not physically meaningful; the formula was not clamped or modified. Treat this only as a model-limitation signal.'
      : undefined,
    notes: [
      'DEMO / illustrative only. Values are not MATLAB-generated and are not validated by results.json.',
      'Volume uses V(t) = V0 + (Qin - Qout) * (t - t0). Chlorine uses R(t) = R0 * exp(-k * (t - t0)).',
      'Comparison is sample-based only (at/below or at/above the reference). No numerical solver, root search, or MATLAB method comparison is run here.',
      'This preview makes no operational or clinical claims.',
    ],
  };
}
