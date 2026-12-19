import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';
export function OilPage() {
  return <ScenarioTemplate cfg={{
    id: 'oil',
    eyebrow: 'Scenario 4 · Fazeel',
    title: 'Cooking oil quality',
    intro: 'Tracks cooking-oil degradation over repeated heating cycles to show when quality falls below a usable limit.',
    context: 'Cooking oil degrades with repeated heating/use. A simple model estimates how quality drops over time or cycles.',
    hazard: 'Oil quality can fall below an illustrative limit, signalling it should be replaced (educational model, not a lab test).',
    model: 'Constant-source linear form / quality model dQ/dt = S - kQ as specified in the contract (including the defined k = 0 limit case).',
    method: 'MATLAB evaluates the model and applies numerical integration (Trapezoidal / Simpson) and root finding as defined, with error analysis against the exact reference.',
    storySlot: 'Oil quality declining across heating cycles (animation asset placeholder).'
  }} />;
}
