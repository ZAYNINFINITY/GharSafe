<div align="center">
<img src="assets/gharsafe-banner.svg" alt="GharSafe — numerical methods for household safety scenarios" width="100%" />

**MTH-307L Numerical Computation semester project**
</div>

## GharSafe V2

An academic MATLAB prototype covering water tank volume and chlorine decay, medication concentration (normal and extra-dose simulations), indoor CO accumulation, and cooking oil quality. All parameters and thresholds are illustrative. This is not a real-world health, safety or engineering decision tool.

MATLAB is the independent numerical engine. Euler, Heun and RK4 solve the model equations; Bisection and Newton–Raphson locate thresholds; Trapezoidal and Simpson integration compare accumulated exposure or quality measures. The web application presents validated MATLAB exports.

## Run MATLAB

Open the uploaded `GharSafeV2/matlab` folder in MATLAB Online or its local equivalent in desktop MATLAB.

```matlab
setupPath
runAllTests
GharSafe
```

Use options 1–5 to simulate default or custom values. The menu automatically exports results after a successful run. `verifyGharSafe` also checks default JSON compatibility, custom runs and native plots.

## Live web dashboard

On Windows, sign in to MATLAB Drive Connector using the same account as MATLAB Online. Keep it running and double-click `web/Start-GharSafe.bat`. The local watcher automatically selects the V2 export and the dashboard polls for updates. See [live demo instructions](web/LIVE-DEMO.md) for setup and verification. Cloud transfer is not the same as local fixture testing.

Build: `cd web`, `npm ci`, `npm run build`.

## Repository structure

- `matlab/` — menu, scenario functions, numerical solvers, root finding, integration, analysis, JSON export and tests.
- `web/` — React/TypeScript read-only visualization, schema checks and sync worker.
- `verification/` — reference MATLAB snapshot.
- `docs/` — numerical contract, schema and project documentation.

The repository remains GharSafe; the local and MATLAB Online project folder may be named GharSafeV2. The main branch contains the full project; matlab-engine contains the independent engine; webapp contains the dashboard and compatible MATLAB engine.

[Contract](docs/contract.md) · [Schema](docs/schema.json) · [Development log](docs/DEVELOPMENT_LOG.md)
