import type { Results } from '../../contract/branded.generated';
import { WaterResults } from './WaterResults';
import { MedicationResults } from './MedicationResults';
import { IntegrationResults } from './IntegrationResults';

type ScenarioId = 'water' | 'medication' | 'co' | 'oil';

export function ScenarioResults({ id, data }: { id: ScenarioId; data: Results }) {
  if (id === 'water') return <WaterResults scenario={data.scenarios.water} />;
  if (id === 'medication') return <MedicationResults scenario={data.scenarios.medication} />;
  if (id === 'co') return <IntegrationResults scenario={data.scenarios.co} yName="CO concentration" />;
  return <IntegrationResults scenario={data.scenarios.oil} yName="Oil quality" />;
}
