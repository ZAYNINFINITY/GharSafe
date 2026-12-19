import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';
import { DemoInputPanel, DemoResultsPanel, waterDemoAdapter } from '../demo';

export function WaterPage() {
  return <ScenarioTemplate cfg={{
    id: 'water',
    eyebrow: 'Scenario 1 · Zain',
    title: 'Water safety',
    intro: 'Tracks household water volume and free-chlorine decay so the user can see when stored water becomes unsafe.',
    context: 'A household stores water for daily use. Over time the tank level can fall below a safe reserve, and disinfectant (chlorine) can decay below an effective level.',
    hazard: 'Unsafe water use: the tank may run too low, or chlorine may drop below the level needed to keep water safe.',
    model: 'Two submodels: water volume (dV/dt = Qin - Qout) and chlorine decay (dC/dt = -kC). Threshold/risk direction is defined in the MATLAB contract.',
    method: 'MATLAB computes the model using Euler, Heun (RK2) and RK4, compares against the exact solution, and reports error metrics and threshold timing.',
    storySlot: 'Water tank: inflow/outflow and chlorine decay over time (animation asset placeholder).',
    demoPreview: (
      <DemoInputPanel
        adapter={waterDemoAdapter}
        title="Try a water demo preview"
        description="Illustrative closed-form preview only. It does not run MATLAB, does not use results.json, and does not compute solver or contract threshold outputs."
        renderResult={(state) => <DemoResultsPanel state={state} />}
      />
    ),
  }} />;
}
