# GharSafe — Handoff

> Single source of truth for a fresh session. Read this first, then `docs/contract.md` (meaning/decisions) and `docs/schema.json` (export shape).

## 1. Project overview
- **What:** GharSafe — MATLAB-based Numerical Computation semester project (MTH-307L). Four household safety models solved with course numerical methods; results compared to analytical answers and shown in a small web dashboard later.
- **Principle:** semester project, not FYP. MATLAB numerical engine is the main academic component. Keep code simple, readable, procedural, and easy to explain in viva. No unnecessary frameworks/abstraction.
- **Repo:** `D:\WORK - ARCHIVE\IMPORTANT CODING DATA AND PROJECTS\PROJECTS\GharSafe` (also on GitHub: `ZAYNINFINITY/GharSafe`). Local git: `main` = stable base; `matlab-engine` = MATLAB work; `webapp` = Phase 5 web work. No commits/push/merge/deploy beyond what was explicitly requested.

## 2. Current phase / status (evidence-based)

| Item | Status | Evidence |
|---|---|---|
| Contract v2.1 + schema 2020-12 | Written | `docs/contract.md`, `docs/schema.json` |
| Phase 3 Step 1 (uniform grid + error analysis + tests) | **34/34 PASS (verified)** | MATLAB Online run; local copy `C:\Users\user\AppData\Local\Temp\opencode\step1_results_from_MATLAB_Online.txt`; deployed diary `/MATLAB Drive/GharSafe/matlab/step1_results.txt` (1,928 bytes) |
| Phase 3 Step 1 deployed-structure verification (`which -all`, no duplicates, byte check) | **PENDING / BLOCKED** | MATLAB Online session logged out (Chrome for Testing shows Sign in). Re-run checks only after sign-in. |
| Phase 3 Step 2 (`exactFirstOrder`, `exactFirstOrderIntegral`, `convergenceOrder` + tests) | **NOT STARTED** | needs explicit approval |
| Phase 4 (JSON export / validateExport / integration) | **NOT STARTED** | — |
| Phase 5 (web app) | **NOT STARTED** | contract §11 defines rules; `web/` not created |
| Instructor project approval | **PROPOSED / pending** | — |

**Not confused:** test execution is done (34/34). Deployed-folder structural verification is still pending.

## 3. Approved scope (do not expand without approval)
- 4 scenarios: **Water** (two submodels: volume + chlorine), **Medication** (educational simulation, bolus elimination + dose event), **Indoor CO**, **Cooking Oil** (constant-source linear model).
- Models (contract): water volume `dV/dt = Qin - Qout`; water chlorine / oil quality-decay form / medication elimination `dX/dt = -kX` (S=0 cases); CO and oil `dX/dt = S - kX` (constant source, has `k==0` limit branch). Exact/analytical solutions required for comparison per contract §11.7 / Step 2.
- Methods: ODE Euler/Heun(RK2)/RK4; integration Composite Trapezoidal + Simpson 1/3; root finding Bisection + Newton-Raphson; error analysis abs/rel/% + summary. `ode45`/`trapz` only as test references (contract §1).
- No new scenarios, no changed equations/thresholds/assumptions without approval. Medication is educational only.

## 4. Actual folder structure (what exists now)

```text
GharSafe/
├─ .gitignore
├─ docs/
│  ├─ contract.md                 # v2.1, source of truth for meaning/decisions
│  ├─ schema.json                 # JSON Schema 2020-12 (export shape)
│  ├─ HANDOFF.md                  # this file
│  ├─ DEVELOPMENT_LOG.md
│  └─ Group8_GharSafe_Proposal.docx
└─ matlab/
   ├─ setupPath.m
   ├─ GharSafe.m                  # skeleton
   ├─ runModule.m                 # skeleton
   ├─ solveODE.m                  # skeleton
   ├─ diffRate.m                  # skeleton (deferred/out of graded scope)
   ├─ errorMetrics.m              # skeleton (old; Step 1 uses analysis/*)
   ├─ exportResults.m             # skeleton
   ├─ exposure.m                  # skeleton
   ├─ pWater.m / pMedicine.m / pCO.m / pOil.m / rootThreshold.m  # skeletons
   ├─ analysis/
   │  ├─ calculateError.m         # DONE Step 1
   │  └─ errorSummary.m           # DONE Step 1
   ├─ shared/
   │  └─ uniformGrid.m            # DONE Step 1
   └─ tests/
      ├─ ghCheck.m / ghClose.m / runAllTests.m
      ├─ testUniformGrid.m        # 3461 bytes
      └─ testCalculateError.m     # 5798 bytes
```

Planned-but-not-created-yet (per contract §2): `matlab/ode/`, `integration/`, `rootfinding/`, `params/`, `scenarios/`, `tests/validateExport.m`, `shared/resolveThreshold.m`, `analysis/convergenceOrder.m`, and the whole `web/` tree (Phase 5 only).

## 5. Simple MATLAB architecture (keep it easy)
- One small function per job; no deep class hierarchy.
- Inputs: scenario params struct (`pWater/pMedicine/pCO/pOil` style) + method choice + step/time settings.
- Flow (conceptual): params -> build grid (`uniformGrid`) -> compute exact/reference -> run numerical method (Euler/Heun/RK4 or Trapz/Simpson) -> root finding for threshold crossing -> error summary (`calculateError`/`errorSummary`) -> print/plot -> (later) export JSON.
- MATLAB is the only numerical engine. Web only reads exported JSON; it never recomputes numbers.

## 6. Team responsibilities
- **Zain Ul Abideen (B24F0357CS083):** Water + Medication, Euler/Heun/RK4, Bisection/Newton for assigned scenarios, error analysis.
- **Fazeel Ahmad Alvi (B24F1139CS095):** CO + Oil, Trapezoidal/Simpson, Bisection/Newton for assigned scenarios, error analysis.
- **Shared:** menu/integration, testing, JSON export, web integration, report/presentation, viva.

## 7. Important contract decisions (recent)
- Grid: strict uniform (`uniformGrid`), reject mismatch (`GharSafe:gridMismatch`); `linspace` endpoints exact.
- Errors: `ref==0` => relative/percent `NaN` (never divide by zero); summaries ignore NaN; JSON uses `null` for not-computed.
- Risk/threshold: `direction below/above` per contract §5; `firstRisk` precedence defined; `threshold.direction` canonical.
- Export: `results.json` atomic write; `meta.generatedAt` must be UTC RFC 3339 `...Z` (contract §7/§11.2); `ajv` + `ajv-formats` for Phase 5 validation.
- C16 Option B (v2.1): publish new `results.json` only when all 4 scenarios succeed; never emit `unavailable`; validation fails and existing file stays untouched.
- D7: `sample` = MATLAB-generated output using illustrative parameters, distinct from `actual`; schema-valid in v2.1.
- §11.7: CO/Oil analytic solutions use `S-kX` closed form; `k==0` exact branch for both state and integral. State form is stable as written. Integral factor `(1-exp(-k*T))/k` is multiplied by `(X0-S/k)` (not by time) and must use `-expm1(-k*T)/k` for small `k*T`.
- §11.9: compile-time branded types are generated (deterministic, no hand edits). Runtime branding happens only in a single `parseResults` boundary after Ajv + invariant checks (`return raw as Results`); Ajv alone does not brand. **This is a spec for Phase 5.1 — not implemented; `web/` does not exist yet.**

## 8. Roadmap (conceptual only — do not implement now)
1. **Step 2 (next, after approval):** `exactFirstOrder.m` + `exactFirstOrderIntegral.m` (closed forms incl. `k==0`) + `convergenceOrder.m` + tests (T-9/T-10 etc. per contract). Proves reference answers.
2. **Step 3:** `solveEuler/Heun/RK4` on the shared grid; compare to exact; error tables.
3. **Step 4:** `integrateTrapezoidal/Simpson` (reject non-uniform grid); exposure/integral comparisons.
4. **Step 5/5b:** `solveBisection/NewtonRaphson` + `resolveThreshold` (single risk/firstRisk logic).
5. **Steps 6–7:** parameter structs (`params/`) with explicit provenance (`course`/`illustrative`).
6. **Steps 8–11:** scenario runners (water volume+chlorine, medication, CO, oil) producing contract-shaped structs.
7. **Step 12:** `exportResults.m` + `validateExport.m` (atomic write, NaN->null, C16 rule, status-provenance audit).
8. **Step 13:** `GharSafe.m` menu wiring; **Step 14:** final MATLAB verification.
9. **Phase 5 (only after Step 12 + approval):** create `web/`, implement §11 (parseResults boundary, no contract math, Ajv+formats, real `results.json`).

## 9. Exact next authorized action
1. Sign in to MATLAB Online (Chrome for Testing) and re-run the **structural verification only** (Section 6 below). Do not rerun/modify tests.
2. Record actual outputs in `docs/DEVELOPMENT_LOG.md`.
3. Stop. **Wait for explicit approval before Step 2.**

## 10. MATLAB Online structural checks (pending)
Run only after sign-in. Record real output; do not fabricate.

```matlab
cd('/MATLAB Drive/GharSafe/matlab')
isfile('shared/uniformGrid.m')
isfile('analysis/calculateError.m')
isfile('analysis/errorSummary.m')
isfile('uniformGrid.m')          % expect 0 (no duplicate in matlab/ root)
isfile('calculateError.m')       % expect 0
which('uniformGrid','-all')
which('calculateError','-all')
d = dir('tests/testUniformGrid.m'); disp(d.bytes)   % expect 3461
isfile('step1_results.txt')      % expect 1 (evidence preserved)
```

Blocked now because MATLAB Online is logged out. No bypass.

## 11. Hard restrictions
- Do not start Step 2 / Phase 4 / Phase 5 implementation.
- Do not modify MATLAB implementation files or test evidence.
- Do not invent verification results.
- Do not commit/push/merge/deploy unless explicitly asked. (This handoff commit/push was explicitly requested.)
