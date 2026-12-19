import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';
export function CoPage() {
  return <ScenarioTemplate cfg={{
    id: 'co',
    eyebrow: 'Scenario 3 · Fazeel',
    title: 'Indoor carbon monoxide (CO)',
    intro: 'Models CO buildup in a room and shows when concentration can reach a dangerous reference level.',
    context: 'A fuel-burning appliance in a closed room can produce carbon monoxide. Ventilation removes it; the balance determines the concentration.',
    hazard: 'CO concentration can rise above a reference threshold, indicating dangerous indoor air conditions.',
    model: 'Constant-source linear model: dC/dt = S - kC (source minus ventilation/removal), with the exact reference solution defined by the contract.',
    method: 'MATLAB evaluates the model and applies numerical integration (Trapezoidal / Simpson) and root finding as defined, with error analysis against the exact reference.',
    storySlot: 'Room filling with CO and ventilation effect (animation asset placeholder).'
  }} />;
}
