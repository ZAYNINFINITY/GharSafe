import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';
export function CoPage() {
  return <ScenarioTemplate cfg={{
    id: 'co',
    eyebrow: 'Scenario 3 · Fazeel',
    title: 'Indoor carbon monoxide (CO)',
    intro: 'Models CO buildup from a fuel-burning appliance and shows when concentration reaches an illustrative reference level.',
    context: 'A fuel-burning heater or stove in a closed room can produce carbon monoxide. Ventilation removes it; the balance determines the modeled concentration.',
    hazard: 'CO concentration can rise above the configured illustrative reference threshold.',
    model: 'Constant-source linear model: dC/dt = S - kC (source minus ventilation/removal), with the exact reference solution defined by the contract.',
    method: 'MATLAB evaluates the model and applies numerical integration (Trapezoidal / Simpson) and root finding as defined, with error analysis against the exact reference.',
  }} />;
}
