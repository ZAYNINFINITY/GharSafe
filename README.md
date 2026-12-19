<div align="center">

<img src="assets/gharsafe-banner.svg" alt="GharSafe — numerical methods for household safety scenarios" width="100%" />

<br />

**A MATLAB-based numerical computation project for exploring household safety scenarios.**

[![MATLAB](https://img.shields.io/badge/MATLAB-R2019b%2B-1f6b4d?style=flat-square&logo=mathworks&logoColor=white)](https://www.mathworks.com/products/matlab.html)
[![Status](https://img.shields.io/badge/project-in%20progress-78845b?style=flat-square)](#current-implementation-and-status)

<br />

[Overview](#project-overview) ·
[Scenarios](#household-scenarios) ·
[Status](#current-implementation-and-status) ·
[Tests](#run-the-matlab-tests) ·
[Documentation](#documentation)

</div>

---

## Project overview

GharSafe is an **MTH-307L Numerical Computation semester project**. It applies numerical methods to four household safety scenarios, with MATLAB as the project's core numerical engine.

The project is being developed as a clear, explainable academic implementation: model assumptions and numerical results should be traceable, and the web dashboard is planned for a later phase. **There is no web dashboard in the repository yet.**

## Household scenarios

| Scenario | Study focus | Status |
|:--|:--|:--|
| 💧 **Water tank** | Tank volume and chlorine decay | Planned |
| 🌫️ **Indoor carbon monoxide** | Indoor CO accumulation | Planned |
| 🍳 **Cooking oil** | Cooking oil quality degradation | Planned |
| 💊 **Medication** | Medication concentration over time | Planned |

> **Educational use only:** the medication scenario is an academic simulation, not medical advice.

## Current implementation and status

| Component | Status |
|:--|:--|
| Shared uniform time grid | Implemented |
| Numerical error metrics and summaries | Implemented |
| MATLAB tests for implemented components | Implemented; Step 1 result recorded as **34/34 checks passed in MATLAB Online** |
| Main menu and scenario simulations | Skeletons |
| Additional numerical methods | Planned |
| JSON export and web dashboard | Planned; not included yet |

The recorded Step 1 verification is documented in the [development log](docs/DEVELOPMENT_LOG.md). The 34 passing checks cover the implemented work; they do not mean the full project is complete.

## Run the MATLAB tests

**Requirements:** MATLAB R2019b or newer (MATLAB desktop or MATLAB Online).

From MATLAB, change to the repository's `matlab` directory and run:

```matlab
setupPath
runAllTests
```

`setupPath` adds the project folders—including the test folder—to the MATLAB path. `runAllTests` currently exercises the implemented uniform-grid and error-analysis components.

## Repository structure

```text
GharSafe/
├── assets/
│   └── gharsafe-banner.svg       # README project banner
├── docs/
│   ├── contract.md               # Numerical and data contract
│   ├── schema.json               # Planned JSON export schema
│   ├── DEVELOPMENT_LOG.md        # Progress and verification record
│   ├── HANDOFF.md                # Status, decisions, and roadmap
│   └── Group8_GharSafe_Proposal.docx
└── matlab/
    ├── analysis/                 # Error calculations and summaries
    ├── shared/                   # Uniform time grid
    ├── tests/                    # MATLAB test harness and tests
    └── *.m                       # MATLAB entry points and scenario skeletons
```

## Documentation

- [Numerical contract](docs/contract.md) — scope, model assumptions, numerical rules, and planned export requirements.
- [JSON schema](docs/schema.json) — specification for the future MATLAB results export.
- [Development log](docs/DEVELOPMENT_LOG.md) — implementation history and recorded verification.
- [Project handoff](docs/HANDOFF.md) — current status, decisions, and roadmap.

## Academic project

| | |
|:--|:--|
| Course | **MTH-307L — Numerical Computation** |
| Project | **GharSafe household safety scenarios** |
| Format | Semester project |
| Current phase | Phase 3, Step 1 complete; subsequent work remains in progress |

All scenario values, assumptions, and interpretations are for academic study. The project is not a substitute for professional health, safety, or engineering advice.
