import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';
export function OilPage() {
  return <ScenarioTemplate cfg={{
    id: 'oil',
    eyebrow: 'Scenario 4 · Fazeel',
    title: 'Cooking oil quality',
    intro: 'Tracks cooking-oil quality over repeated heating cycles against an illustrative reference level.',
    context: 'Cooking oil degrades with repeated heating and reuse. A simplified model estimates how quality drops over successive cycles.',
    hazard: 'Oil quality can fall below the configured illustrative reference threshold (educational model, not a laboratory test).',
    model: 'Quality-decay model dQ/dt = -k*Q (S = 0 in the reported MATLAB run), expressed in the contract as dQ/dt = S - kQ with a defined k = 0 limit case.',
    method: 'MATLAB evaluates the model and applies numerical integration (Trapezoidal / Simpson) and root finding as defined, with error analysis against the exact reference.',
  }} />;
}
