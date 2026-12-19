# GharSafe

GharSafe is a MATLAB-based numerical computation semester project (MTH-307L) exploring household safety scenarios. The MATLAB numerical engine is the core of the project; a web dashboard is planned for a later phase and is not included yet.

## Scenarios

- Water tank volume and chlorine decay
- Indoor carbon monoxide (CO) accumulation
- Cooking oil quality degradation
- Medication concentration (educational simulation only)

## Project status

The project is in progress. The current implemented work includes a shared uniform time grid, numerical error metrics and summaries, and their MATLAB tests. The main menu and scenario simulations are still skeletons; the other numerical methods and JSON/web export are planned, not complete.

The development log records that the implemented Step 1 tests passed 34/34 checks in MATLAB Online. See [`docs/DEVELOPMENT_LOG.md`](docs/DEVELOPMENT_LOG.md) for the evidence and current status. For model assumptions and implementation requirements, see [`docs/contract.md`](docs/contract.md); for a current handoff and roadmap, see [`docs/HANDOFF.md`](docs/HANDOFF.md).

## Run the implemented MATLAB tests

1. Clone the repository and open MATLAB.
2. Change to the repository's `matlab` directory.
3. Run:

```matlab
setupPath
runAllTests
```

`setupPath` adds the project folders to the MATLAB path, including the test functions. These tests cover currently implemented components; they do not imply that the full GharSafe simulations are complete.

## Repository layout

- `matlab/` — MATLAB source code and tests
- `docs/contract.md` — numerical and data contract
- `docs/schema.json` — JSON export schema
- `docs/DEVELOPMENT_LOG.md` — chronological implementation and verification notes
- `docs/HANDOFF.md` — project status, decisions, and roadmap
