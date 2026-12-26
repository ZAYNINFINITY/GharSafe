# GharSafe scenario films
Reference: Lemo-Opuscar by Lemomo (LemoLab), [director and technique guides](https://github.com/lemomo-ai/lemo-opuscar) and Isometric People Scene / Scale Zoom Explainer. We use their general story-first, cutaway and deterministic-film principles, not their assets or demo code. Original educational illustrations; silent for live narration.

Each film is exactly 30 s: hook (0–5), invisible mechanism (5–11), mathematical model (11–17), methods (17–24), MATLAB result handoff (24–30). Visuals are qualitative, not measured data or safety recommendations.

| Film | Hook | Reveal | Model | Methods | Ending |
|---|---|---|---|---|---|
| Water | Family uses tank water | Underground tank, inflow/outflow and disinfectant decay | dV/dt = Qin − Qout; dR/dt = −kR | Euler, Heun, RK4; exact comparison and roots | volume/decay plots and threshold time in MATLAB |
| Medication | A person takes a prescribed dose | Concentration falls; an extra bolus is a modelled jump | dC/dt = −kC; ΔC = dose/Vd | three ODE solvers, exact and roots | normal/extra-dose MATLAB curves |
| Indoor CO | A fuel-burning heater in a room | Invisible source and ventilation | dC/dt = S − kC | ODE solvers; trapezoidal/Simpson of exact series; roots | concentration and integrated exposure |
| Oil | Oil used repeatedly in kitchen | Heat cycles alter quality; colour is not a measurement | dQ/dt = −kQ (S = 0) | ODE solvers; trapezoidal/Simpson, roots | quality curve and cumulative quality index |

All visual lines are illustrations, unscaled, and never exported as numerical results. No audio or stock materials. The same film can be paused, replayed, or made full-screen in standard browser video controls.
