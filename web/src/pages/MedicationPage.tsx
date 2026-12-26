import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';

export function MedicationPage() {
  return <ScenarioTemplate cfg={{
    id: 'medication',
    eyebrow: 'Scenario 2 · Zain',
    title: 'Medication concentration',
    intro: 'An educational simulation of how a modeled medicine concentration falls after a dose and when it crosses a reference level.',
    context: 'After a dose, the modeled amount of medicine decreases over time. A simplified model helps explain timing; it is not medical advice.',
    hazard: 'Concentration can fall below a lower reference level or cross an upper reference level after an extra dose, based on the configured illustrative threshold.',
    model: 'Simplified bolus elimination: dC/dt = -kC (with the dose event handled per contract). Educational simulation only.',
    method: 'MATLAB computes the time response with Euler, Heun (RK2) and RK4, compares with the exact solution, and reports errors and threshold/risk timing.',
  }} />;
}
