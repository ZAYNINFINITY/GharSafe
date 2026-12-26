import { ScenarioTemplate } from '../components/scenario/ScenarioTemplate';

export function WaterPage() {
  return <ScenarioTemplate cfg={{
    id: 'water',
    eyebrow: 'Scenario 1 · Zain',
    title: 'Water safety',
    intro: 'Tracks household water volume and free-chlorine decay against illustrative reference levels.',
    context: 'A household stores water for daily use. Over time the tank level can fall below a reserve, and disinfectant (chlorine) can decay below an effective level.',
    hazard: 'A low tank level or low chlorine residual is flagged when the modeled trajectory crosses its configured illustrative threshold.',
    model: 'Two submodels: water volume (dV/dt = Qin - Qout) and chlorine decay (dR/dt = -kR). Threshold/risk direction is defined in the MATLAB contract.',
    method: 'MATLAB computes the model using Euler, Heun (RK2) and RK4, compares against the exact solution, and reports error metrics and threshold timing.',
  }} />;
}
