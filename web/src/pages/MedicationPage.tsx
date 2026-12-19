import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';
import { DemoInputPanel, DemoResultsPanel, medicationDemoAdapter } from '../demo';

export function MedicationPage() {
  return <ScenarioTemplate cfg={{
    id: 'medication',
    eyebrow: 'Scenario 2 · Zain',
    title: 'Medication concentration',
    intro: 'An educational simulation of how a medicine concentration falls after a dose and when it crosses a reference level.',
    context: 'After a dose, the amount of medicine in the body decreases over time. A simplified model helps explain timing; it is not medical advice.',
    hazard: 'Concentration can fall below a reference level (or cross a defined limit), which the model flags based on the configured threshold.',
    model: 'Simplified bolus elimination: dC/dt = -kC (with dose event handled per contract). Educational simulation only.',
    method: 'MATLAB computes the time response with Euler, Heun (RK2) and RK4, compares with the exact solution, and reports errors and threshold/risk timing.',
    storySlot: 'Medication level rising at dose then decaying (animation asset placeholder).',
    demoPreview: (
      <DemoInputPanel
        adapter={medicationDemoAdapter}
        title="Try a medication demo preview"
        description="Illustrative concentration preview only. It does not run MATLAB, does not use results.json, and is not a clinical tool."
        renderResult={(state) => <DemoResultsPanel state={state} />}
      />
    ),
  }} />;
}
