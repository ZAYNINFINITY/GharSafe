export type {
  DemoAdapter,
  DemoFieldOption,
  DemoFieldSpec,
  DemoMetric,
  DemoMode,
  DemoResult,
  DemoSeries,
  DemoSeriesPoint,
  DemoState,
  DemoStatus,
  DemoTable,
  DemoTableColumn,
  DemoTone,
  DemoValidationResult,
  DemoValues,
} from './types';

export { validateDemoValues, getDemoDefaultValues } from './validate';
export { useDemoState } from './useDemoState';
export { DemoBadge, DemoNotice } from './DemoBadge';
export { DemoField } from './DemoField';
export { DemoInputPanel } from './DemoInputPanel';
export { DemoMetricCards } from './DemoMetricCards';
export { DemoChart } from './DemoChart';
export { DemoTableView } from './DemoTable';
export { DemoResultsPanel } from './DemoResultsPanel';

export { waterDemoAdapter } from './scenarios/water/waterAdapter';
export type { WaterDemoValues } from './scenarios/water/waterIllustrative';

export { medicationDemoAdapter } from './scenarios/medication/medicationAdapter';
export type { MedicationDemoValues } from './scenarios/medication/medicationIllustrative';
