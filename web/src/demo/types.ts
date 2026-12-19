/**
 * Phase B demo-foundation types.
 *
 * ISOLATION RULES:
 * - Plain TypeScript only. No imports from ../contract/* and no branded MATLAB types.
 * - Demo data shaped by these types is illustrative only and MUST NOT be presented
 *   as genuine MATLAB output.
 * - Future genuine MATLAB integration replaces demo data sources/adapters, not the
 *   genuine ResultsContext/parseResults/schema validation pipeline.
 */

export type DemoMode = 'demo';

export type DemoStatus = 'idle' | 'invalid' | 'ready';

export type DemoTone = 'neutral' | 'ok' | 'warn' | 'danger' | 'info';

export interface DemoFieldOption {
  value: string;
  label: string;
}

export interface DemoFieldSpec {
  key: string;
  label: string;
  type: 'number' | 'text' | 'select';
  unit?: string;
  hint?: string;
  placeholder?: string;
  min?: number;
  max?: number;
  step?: number | 'any';
  required?: boolean;
  options?: DemoFieldOption[];
}

export type DemoValues = Record<string, string>;

export interface DemoValidationResult {
  ok: boolean;
  /** Field-keyed messages. Missing key means the field is valid. */
  errors: Record<string, string>;
}

export interface DemoSeriesPoint {
  x: number;
  y: number | null;
}

export interface DemoSeries {
  id: string;
  label: string;
  color: string;
  dashed?: boolean;
  points: DemoSeriesPoint[];
  /** Axis labels for the chart. Defaults keep Phase B behaviour unchanged. */
  xLabel?: string;
  yLabel?: string;
}

export interface DemoMetric {
  id: string;
  label: string;
  /** Pre-formatted display value. Demo UI does not compute scientific values. */
  value: string;
  note?: string;
  tone?: DemoTone;
}

export interface DemoTableColumn {
  key: string;
  header: string;
}

export interface DemoTable {
  id: string;
  title: string;
  columns: DemoTableColumn[];
  rows: Array<Record<string, string>>;
  note?: string;
}

export interface DemoResult {
  /** Always 'demo' so UI can label it unambiguously. */
  mode: DemoMode;
  headline: string;
  summary: string;
  metrics: DemoMetric[];
  series: DemoSeries[];
  tables: DemoTable[];
  /** Plain-language notes; must be labeled illustrative by the UI. */
  notes: string[];
  /** Optional model-limitation warning shown as a demo notice (illustrative only). */
  warning?: string;
}

export interface DemoState<TValues extends DemoValues = DemoValues> {
  values: TValues;
  errors: Record<string, string>;
  touched: Record<string, boolean>;
  status: DemoStatus;
  /** Illustrative result payload supplied by a demo adapter; never MATLAB output. */
  result: DemoResult | null;
}

/**
 * Replacement point for future integration.
 * A real adapter may map validated MATLAB-backed inputs to a display model,
 * but it MUST NOT bypass schema/parseResults/ResultsContext for genuine results.
 */
export interface DemoAdapter<TValues extends DemoValues = DemoValues> {
  id: string;
  label: string;
  initialValues: TValues;
  fields: DemoFieldSpec[];
  validate: (values: TValues) => DemoValidationResult;
  /**
   * Produces an illustrative demo result for UI preview only.
   * Phase B provides no scenario-specific implementation.
   */
  buildResult?: (values: TValues) => DemoResult;
}
