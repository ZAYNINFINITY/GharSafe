import type { DemoMetric, DemoResult, DemoSeries, DemoTable, DemoSeriesPoint } from '../../types';
import { buildSampleTimes, formatPreviewNumber, formatTimeLabel, parseFiniteNumber, validatePreviewGrid } from '../shared/previewGrid';

export type MedicationDemoValues = {
  t0: string;
  t1: string;
  h: string;
  direction: string;
  C0: string;
  k: string;
  threshold: string;
  extraDoseTime: string;
  extraDeltaC: string;
};

type ComparisonDirection = 'below' | 'above';

type Sample = {
  t: number;
  value: number;
};

type ExtraEvent = {
  time: number;
  delta: number;
};

const NORMAL_COLOR = '#2f6ea8';
const EVENT_COLOR = '#8a5a2b';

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

function firstMatchingSample(samples: Sample[], reference: number, comparison: ComparisonDirection): string {
  const match = samples.find((s) => isMatch(s.value, reference, comparison));
  if (!match) return `No matching sample (${comparisonLabel(comparison).toLowerCase()})`;
  return `t = ${formatTimeLabel(match.t)} h`;
}

function uniqueSortedTimes(times: number[]): number[] {
  const unique = Array.from(new Set(times.map((t) => Number(t.toPrecision(12)))));
  return unique.sort((a, b) => a - b);
}

function toPoints(samples: Sample[]): DemoSeriesPoint[] {
  return samples.map((s) => ({ x: s.t, y: s.value }));
}

function buildCheckpointTable(
  id: string,
  title: string,
  samples: Sample[],
  reference: number,
  comparison: ComparisonDirection,
): DemoTable {
  return {
    id,
    title,
    note: `Illustrative preview samples only. Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(reference)} mg/L.`,
    columns: [
      { key: 'time', header: 'Time (h)' },
      { key: 'value', header: 'Preview value (mg/L)' },
      { key: 'match', header: 'Comparison met?' },
    ],
    rows: samples.map((s) => ({
      time: formatTimeLabel(s.t),
      value: formatPreviewNumber(s.value),
      match: isMatch(s.value, reference, comparison) ? 'Yes' : 'No',
    })),
  };
}

function phaseRows(
  id: string,
  title: string,
  samples: Sample[],
  reference: number,
  comparison: ComparisonDirection,
  phase: string,
): DemoTable {
  return {
    id,
    title,
    note: `Illustrative samples at the exact event boundary. Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(reference)} mg/L.`,
    columns: [
      { key: 'phase', header: 'Phase' },
      { key: 'time', header: 'Time (h)' },
      { key: 'value', header: 'Preview value (mg/L)' },
      { key: 'match', header: 'Comparison met?' },
    ],
    rows: samples.map((s) => ({
      phase,
      time: formatTimeLabel(s.t),
      value: formatPreviewNumber(s.value),
      match: isMatch(s.value, reference, comparison) ? 'Yes' : 'No',
    })),
  };
}

export function buildMedicationIllustrativeResult(values: MedicationDemoValues): DemoResult {
  const t0 = parseFiniteNumber(values.t0, 'Start time');
  const t1 = parseFiniteNumber(values.t1, 'End time');
  const h = parseFiniteNumber(values.h, 'Preview step');
  const comparison = parseDirection(values.direction);
  const initialConcentration = parseFiniteNumber(values.C0, 'Initial concentration');
  const eliminationRate = parseFiniteNumber(values.k, 'Elimination rate');
  const reference = parseFiniteNumber(values.threshold, 'Reference concentration');

  const gridErrors = validatePreviewGrid(t0, t1, h);
  if (gridErrors.length > 0) throw new Error(gridErrors[0]);

  const rawEventTime = values.extraDoseTime.trim();
  const rawEventJump = values.extraDeltaC.trim();
  let event: ExtraEvent | null = null;
  if (rawEventTime !== '' || rawEventJump !== '') {
    if (rawEventTime === '' || rawEventJump === '') {
      throw new Error('Extra event time and extra event jump must be provided together.');
    }
    const eventTime = parseFiniteNumber(rawEventTime, 'Extra event time');
    const eventJump = parseFiniteNumber(rawEventJump, 'Extra event jump');
    if (!(eventTime > t0 && eventTime <= t1)) {
      throw new Error('Extra event time must be greater than start time and less than or equal to end time.');
    }
    if (eventJump < 0) throw new Error('Extra event jump must be at least 0.');
    event = { time: eventTime, delta: eventJump };
  }

  const gridTimes = buildSampleTimes(t0, t1, h);
  const normalAt = (t: number): number => initialConcentration * Math.exp(-eliminationRate * (t - t0));
  const eventAt = (t: number, e: ExtraEvent): number =>
    normalAt(t) + e.delta * Math.exp(-eliminationRate * (t - e.time));

  const normalTimes = event ? uniqueSortedTimes([...gridTimes, event.time]) : gridTimes;
  const normalSamples: Sample[] = normalTimes.map((t) => ({ t, value: normalAt(t) }));

  const beforeSamples: Sample[] = [];
  const afterSamples: Sample[] = [];
  const effectiveEventSamples: Sample[] = [];

  if (event) {
    const e = event;
    const beforeTimes = uniqueSortedTimes([...gridTimes.filter((t) => t <= e.time), e.time]);
    const afterTimes = uniqueSortedTimes([e.time, ...gridTimes.filter((t) => t > e.time)]);
    beforeSamples.push(...beforeTimes.map((t) => ({ t, value: normalAt(t) })));
    afterSamples.push(...afterTimes.map((t) => ({ t, value: eventAt(t, e) })));

    const effectiveTimes = uniqueSortedTimes([...gridTimes.filter((t) => t < e.time), e.time, ...gridTimes.filter((t) => t > e.time)]);
    effectiveEventSamples.push(...effectiveTimes.map((t) => ({
      t,
      value: t < e.time ? normalAt(t) : eventAt(t, e),
    })));
  }

  const eventTimeLabel = event ? formatTimeLabel(event.time) : '—';
  const metrics: DemoMetric[] = [
    { id: 'c0', label: 'C(t0)', value: `${formatPreviewNumber(initialConcentration)} mg/L`, note: 'Illustrative start concentration' },
    {
      id: 'c-end-normal',
      label: 'C(tEnd) normal',
      value: `${formatPreviewNumber(normalSamples[normalSamples.length - 1]?.value ?? initialConcentration)} mg/L`,
      note: 'Illustrative end value without an extra event',
    },
    {
      id: 'c-first-normal',
      label: 'First matching normal sample',
      value: firstMatchingSample(normalSamples, reference, comparison),
      note: `Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(reference)} mg/L`,
    },
  ];

  if (event) {
    metrics.push(
      {
        id: 'c-end-event',
        label: 'C(tEnd) with extra event',
        value: `${formatPreviewNumber(afterSamples[afterSamples.length - 1]?.value ?? initialConcentration)} mg/L`,
        note: 'Illustrative end value after direct concentration superposition',
      },
      {
        id: 'c-first-event',
        label: 'First matching extra-event sample',
        value: firstMatchingSample(effectiveEventSamples, reference, comparison),
        note: `Comparison: ${comparisonLabel(comparison).toLowerCase()} ${formatPreviewNumber(reference)} mg/L`,
      },
      {
        id: 'event-time',
        label: 'Extra event time',
        value: `${eventTimeLabel} h`,
        note: 'Exact time; not snapped to the preview grid',
      },
      {
        id: 'event-jump',
        label: 'Extra event jump',
        value: `${formatPreviewNumber(event.delta)} mg/L`,
        note: 'Supplied directly as ΔC; no mg conversion',
      },
    );
  }

  const series: DemoSeries[] = [
    {
      id: 'medication-normal-demo',
      label: 'Concentration — normal (illustrative)',
      color: NORMAL_COLOR,
      xLabel: 'Time (h)',
      yLabel: 'Concentration (mg/L)',
      points: toPoints(normalSamples),
    },
  ];

  if (event) {
    series.push(
      {
        id: 'medication-before-event-demo',
        label: `Concentration — before ${eventTimeLabel} h (illustrative)`,
        color: EVENT_COLOR,
        xLabel: 'Time (h)',
        yLabel: 'Concentration (mg/L)',
        points: toPoints(beforeSamples),
      },
      {
        id: 'medication-after-event-demo',
        label: `Concentration — after ${eventTimeLabel} h (illustrative)`,
        color: EVENT_COLOR,
        xLabel: 'Time (h)',
        yLabel: 'Concentration (mg/L)',
        points: toPoints(afterSamples),
      },
    );
  }

  const tables: DemoTable[] = [
    {
      id: 'medication-event-table',
      title: 'Extra event (illustrative)',
      note: 'The jump is supplied directly as a concentration change; no amount-in-mg conversion is performed.',
      columns: [
        { key: 'time', header: 'Time (h)' },
        { key: 'jump', header: 'ΔC (illustrative mg/L)' },
        { key: 'note', header: 'Note' },
      ],
      rows: event
        ? [{ time: eventTimeLabel, jump: formatPreviewNumber(event.delta), note: 'Exact event time; not snapped to preview grid' }]
        : [{ time: '—', jump: '—', note: 'No extra event supplied; normal-only preview.' }],
    },
    buildCheckpointTable('medication-normal-table', 'Normal checkpoints (illustrative)', normalSamples, reference, comparison),
  ];

  if (event) {
    tables.push(phaseRows('medication-before-event-table', 'Before-event checkpoints (illustrative)', beforeSamples, reference, comparison, 'Before event'));
    tables.push(phaseRows('medication-after-event-table', 'After-event checkpoints (illustrative)', afterSamples, reference, comparison, 'After event'));
  }

  return {
    mode: 'demo',
    headline: 'Medication — illustrative bolus preview',
    summary: event
      ? 'Illustrative concentration preview with an extra event shown at its exact time using separate before/after segments. No MATLAB run and no solver comparison.'
      : 'Illustrative concentration preview for the normal run only. No extra event was supplied, no MATLAB run, and no solver comparison.',
    metrics,
    series,
    tables,
    notes: [
      'DEMO / illustrative only. Values are not MATLAB-generated and are not validated by results.json.',
      'Normal curve uses C(t) = C0 * exp(-k * (t - t0)). The extra event uses direct ΔC superposition; no mg conversion is attempted.',
      'The event is represented at its exact time with separate before/after segments; no line is interpolated across the jump.',
      'Comparison is sample-based only (at/below or at/above the reference). No root finding is run here.',
      'This preview is not medical advice and makes no clinical claims.',
    ],
  };
}
