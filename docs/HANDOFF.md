# GharSafe — Handoff

> Single source of truth for a fresh session. Read this first, then `docs/contract.md` (meaning/decisions) and `docs/schema.json` (export shape).

## PRIMARY AGENT RESUME POINT

### Latest checkpoint — one-click MATLAB-to-web workflow (2026-12-19)

**This checkpoint supersedes the older resume bullets immediately below where their status differs.**

- **Exact current state:** MATLAB `GharSafe` now runs all four scenarios, prints final results/statuses, and exports genuine JSON on Run. The active MATLAB Online copy of `GharSafe.m` was updated and byte-verified against the local source; two MATLAB Online runs regenerated the export. A local watcher was implemented to validate and atomically copy unchanged JSON bytes from a MATLAB Drive Connector-synced path into the web app. No local synced Drive root was detected, so the real local transfer and dashboard readiness remain blocked.
- **Last completed checkpoint:** Both MATLAB Online exports were **27,252 bytes**, schema **2.1**, `valid=1`, `issues=0`, and had `sample` statuses for Water, Medication, Indoor CO, and Cooking Oil. `meta.generatedAt` changed from `2026-12-18T20:01:27Z` to `2026-12-18T20:01:29Z`. The subsequent MATLAB suite passed **195/195, 0 failed**. This synced Drive baseline excludes local helper changes and `testLabManualFunctions.m`. Local results validation and build passed only in expected missing-data mode; the existing Vite chunk-size warning remains.
- **Exact local files changed in this checkpoint:** `matlab/GharSafe.m`, `web/package.json`, `web/scripts/check-results.mjs`, new `web/scripts/sync-matlab-results.mjs`, `docs/HANDOFF.md`, and `docs/DEVELOPMENT_LOG.md`. MATLAB Online `/MATLAB Drive/GharSafe/matlab/GharSafe.m` was also updated and byte-verified. Other pre-existing dirty files were preserved. No commit, push, merge, reset, stash, or deployment was performed.
- **Important implementation decisions:** MATLAB remains the only numerical source; the web app remains read-only. The runner uses existing `runAllScenarios(true)` and MATLAB export validation. The watcher polls once per second, validates stable snapshots using the existing schema/invariant checker, copies exact bytes atomically, and reports errors. The web app already fetches with `cache: 'no-store'`; refresh after a successful sync should load current data. Initial setup requires a working MATLAB Drive Connector sync root and the watcher running.
- **Tests actually run:** MATLAB Online `GharSafe` twice; MATLAB JSON validation twice (`valid=1`, `issues=0`, schema 2.1); MATLAB `setupPath; rehash; summary=runAllTests();` **195/195 PASS, 0 failed** (helpers excluded). Local `npm run check-results` passed only because results were absent; `npm run build` passed (953 modules, existing Vite warning); `node --check scripts/sync-matlab-results.mjs` passed; malformed JSON was rejected with exit 1 without creating destination; Windows atomic replacement behavior passed; `git diff --check` found no whitespace errors (existing LF/CRLF warnings).
- **Tests not run:** The helper test and local helper code remain unsynced and not MATLAB-tested. The watcher has not copied a valid genuine source, local schema validation/build with genuine JSON have not run, and the dashboard's genuine-data ready state and all four module displays have not been verified.
- **Blockers:** No local MATLAB Drive sync folder/process was detected. Therefore `/MATLAB Drive/GharSafe/web/public/data/results.json` is not present at local `web/public/data/results.json`; the bridge's successful copy path and dashboard update are unverified. MATLAB Drive still reports `exist(fullfile('tests','testLabManualFunctions.m'),'file') == 0`. The 195/195 baseline is not verification of local helper changes.
- **Files OpenCode must preserve:** All current uncommitted changes, especially Water/Medication fixes and tests (`matlab/scenarios/resolveThreshold.m`, `matlab/scenarios/medicationDose.m`, `matlab/tests/testWaterModule.m`, `matlab/tests/testMedicationModule.m`, `matlab/tests/testSolverFoundation.m`), export/validation (`matlab/exportResults.m`, `matlab/tests/validateExport.m`), CP-1 folders (`matlab/ode/`, `matlab/integration/`, `matlab/rootfinding/`), and helper implementations/tests (`matlab/solveODE.m`, `matlab/diffRate.m`, `matlab/exposure.m`, `matlab/rootThreshold.m`, `matlab/errorMetrics.m`, `matlab/tests/testLabManualFunctions.m`).
- **Next actions, in order:** (1) Inspect `git status --short`, this section, and the newest log entry. (2) Establish MATLAB Drive Connector sync and identify its actual root. (3) Start the watcher with the command below and confirm `[SYNCED]` timestamp/hash. (4) Run `npm run check-results` and `npm run build` against local genuine data. (5) Start the app and verify ready state plus all four scenario data/statuses. (6) Run MATLAB `GharSafe` again, confirm a second watcher update, refresh the app, and verify it is not stale. (7) Sync local helper/test files, verify their versions, run `testLabManualFunctions` and the complete suite, and record actual results. (8) Update this handoff/log. Commit only after all end-to-end checks pass.
- **Resume commands:**
  ```matlab
  cd('/MATLAB Drive/GharSafe/matlab')
  setupPath; clear functions; rehash; summary = runAllTests();
  [resultsAll, paramConfig, outPath] = runAllScenarios(true);
  decoded = jsondecode(fileread(outPath));
  [jsonOk, jsonIssues] = validateExport(decoded, paramConfig);
  ```
  ```powershell
  Set-Location 'D:\WORK - ARCHIVE\IMPORTANT CODING DATA AND PROJECTS\PROJECTS\GharSafe\web'
  $matlabDriveRoot = '<actual MATLAB Drive Connector sync root>'
  npm run sync-matlab-results -- "$matlabDriveRoot\GharSafe\web\public\data\results.json" --watch
  # In another PowerShell window, after [SYNCED]:
  npm run check-results
  npm run build
  npm run dev -- --host 127.0.0.1
  ```
- **Coordination:** The earlier helper archive upload failed, but the main runner was later updated directly in MATLAB Online; these are separate results. Existing CP-1/CP-2 implementation and unrelated dirty files were preserved. No commit was made because local genuine-data integration remains unverified.

- **Exact current state (2026-12-19):** Four-scenario MATLAB source and read-only web app are present. The latest MATLAB Online Drive baseline rerun passed **195/195, 0 failed** and a fresh `runAllScenarios(true)` export validated with zero issues. That baseline excludes the local helper changes. A fresh MATLAB Drive check still returns `exist(fullfile('tests','testLabManualFunctions.m'),'file') == 0`; the five helper names resolve to existing Drive files, but their contents have not been synchronized from the local checkout. Local `matlab/tests/testLabManualFunctions.m` exists, and local helpers remain MATLAB-untested. The genuine JSON remains in MATLAB Drive, not local `web/public/data/results.json`.
- **Last completed checkpoint:** MATLAB Online baseline suite rerun: **195/195 PASS, 0 failed** (does not include local helper additions). A fresh genuine export wrote `/MATLAB Drive/GharSafe/web/public/data/results.json` (**27,252 bytes**); `validateExport` returned `valid=1`, `issues=0`, schema `2.1`, with Water, Medication, CO, and Oil all `sample` (illustrative parameters). Local `npm run check-results` and `npm run build` passed in honest missing-data mode; the dashboard ready state against genuine data remains unverified. The Dec 19 synchronization retry also completed without writing remote files: the Files-panel click was intercepted by the Command Window overlay, and the typed archive payload was incomplete, so no decode, extraction, or upload was attempted.
- **Exact files changed in this checkpoint:** Earlier implementation changed `matlab/scenarios/resolveThreshold.m`, `matlab/tests/testWaterModule.m`, `matlab/solveODE.m`, `matlab/diffRate.m`, `matlab/exposure.m`, `matlab/rootThreshold.m`, `matlab/errorMetrics.m`, `matlab/tests/runAllTests.m`, and new `matlab/tests/testLabManualFunctions.m`. The Dec 18/19 handoff continuations and this synchronization retry changed only `docs/HANDOFF.md` and `docs/DEVELOPMENT_LOG.md`; no MATLAB source/test file or JSON was written locally or in MATLAB Drive during these continuations.
- **Implementation decisions / assumptions:** A threshold reached exactly on a Water simulation grid point is a found crossing. The Chlorine test now reflects its actual inputs (`R0=2` above threshold `1`, initially safe; the later crossing is found). The legacy helpers call the existing course-level solvers, manual integrators, and shared error function; Simpson reports when its odd final interval is dropped. `rootThreshold` uses the analytical first-order state, filters by configured risk direction, and refuses medication dose-event inputs rather than treating a jump as a continuous root. Parameter/provenance values remain illustrative; no real-world safety or clinical claim is made.
- **Tests actually run:** MATLAB Online R2026b Update 2: `setupPath; clear functions; rehash; summary=runAllTests();` **195/195 PASS, 0 failed** on the current Drive tree; the local helper test is not part of that tree. `exist(fullfile('tests','testLabManualFunctions.m'),'file')` returned `0`. Fresh `runAllScenarios(true)` plus `jsondecode` and `validateExport` returned **27,252 bytes, valid=1, issues=0, schema 2.1**, and statuses `sample,sample,sample,sample`. Local `npm run check-results` and `npm run build` **PASS**; both reported the expected missing local JSON. Build transformed 953 modules and retained the existing Vite >500 kB warning.
- **Tests not run:** New `testLabManualFunctions()` and the local helper implementation changes have not been run in MATLAB because they were not synced to Drive. The web app has not loaded the genuine Drive JSON, so its ready state against MATLAB output is unverified.
- **Known unresolved issues / blockers:** MATLAB Online and the local checkout are not fully synchronized. The 7,103-byte local helper archive was not transferred: the Files-panel action was blocked by the Command Window overlay, and the attempted MATLAB command-window hex payload measured 14,157 characters instead of the expected 14,206; the temporary variable was cleared before any decode/extraction/write. The helper test remains absent from Drive and unrun. The genuine JSON currently exists only at `/MATLAB Drive/GharSafe/web/public/data/results.json`; local `web/public/data/results.json` is absent, so local genuine-data dashboard validation is blocked. The Vite chunk-size warning is non-blocking.
- **Status distinction:** Completed and verified: the MATLAB Drive baseline suite/export and local web build/results check in missing-results mode. Implemented locally but not MATLAB-verified: `solveODE.m`, `diffRate.m`, `exposure.m`, `rootThreshold.m`, and `errorMetrics.m`. Blocked: helper synchronization and exact JSON transfer. Not run: `testLabManualFunctions`, a full suite including those local helpers, dashboard genuine-data ready state, and all four genuine-result module displays.
- **Files OpenCode must not overwrite:** preserve all uncommitted work, especially `matlab/scenarios/resolveThreshold.m`, `matlab/scenarios/medicationDose.m`, `matlab/tests/testWaterModule.m`, `matlab/tests/testMedicationModule.m`, `matlab/tests/testSolverFoundation.m`, `matlab/exportResults.m`, `matlab/tests/validateExport.m`, the CP-1 folders (`matlab/ode/`, `matlab/integration/`, `matlab/rootfinding/`), and this checkpoint's helper implementations/test. No commit, push, merge, reset, or stash was performed.
- **Tomorrow's exact execution sequence (do not mark a step complete without evidence):**
  1. Inspect the repository state and read this resume section plus the latest development-log entry.
  2. Identify and inspect the current local versions of `matlab/solveODE.m`, `matlab/diffRate.m`, `matlab/exposure.m`, `matlab/rootThreshold.m`, `matlab/errorMetrics.m`, `matlab/tests/testLabManualFunctions.m`, and `matlab/tests/runAllTests.m`.
  3. Establish a working MATLAB Drive synchronization route before attempting transfer.
  4. Transfer only those required helper/test files, preserving all other MATLAB Drive files and the existing Water/Medication fixes.
  5. Confirm in MATLAB Drive that each expected file is present and current.
  6. Run `testLabManualFunctions.m` in MATLAB Online.
  7. Run the complete MATLAB test suite after the helper test is registered.
  8. Save the actual test output and record exact passed/failed counts.
  9. Investigate and fix only failures reproduced by that run; do not expand scope.
  10. Regenerate genuine results with `runAllScenarios(true)` and validate the exported JSON using the existing MATLAB validator.
  11. Transfer the exact MATLAB-generated JSON to local `web/public/data/results.json`; do not recreate or edit its numerical contents.
  12. Run `npm run check-results` and `npm run build` from `web/`.
  13. Verify the dashboard reaches its genuine-data ready state and inspect all four module displays/statuses.
  14. Update this handoff and the development log with only evidence-backed outcomes.
- **Exact resume commands:**
  ```matlab
  cd('/MATLAB Drive/GharSafe/matlab')
  setupPath; clear functions; rehash; summary = runAllTests();
  water = testWaterModule(); medication = testMedicationModule();
  student2 = testStudent2Modules(); appConfig = testApplicationConfig();
  labManual = testLabManualFunctions();
  [resultsAll, paramConfig, outPath] = runAllScenarios(true);
  decoded = jsondecode(fileread(outPath));
  [jsonOk, jsonIssues] = validateExport(decoded, paramConfig);
  ```
  ```powershell
  Set-Location 'D:\WORK - ARCHIVE\IMPORTANT CODING DATA AND PROJECTS\PROJECTS\GharSafe\web'
  npm run build
  npm run check-results
  ```
- **Coordination:** Existing CP-1/CP-2 numerical methods and Medication tests were preserved. Earlier work changed the Water threshold boundary logic and corrected its contradictory Chlorine test expectation; the Dec 18/19 handoff-only continuations did not alter source, tests, web files, or results. OpenCode should inspect the dirty worktree and review the recorded diffs before continuing.

## 1. Project overview
- **What:** GharSafe — MATLAB-based Numerical Computation semester project (MTH-307L). Four household safety models solved with course numerical methods; results compared to analytical answers and shown in a small web dashboard later.
- **Principle:** semester project, not FYP. MATLAB numerical engine is the main academic component. Keep code simple, readable, procedural, and easy to explain in viva. No unnecessary frameworks/abstraction.
- **Repo:** `D:\WORK - ARCHIVE\IMPORTANT CODING DATA AND PROJECTS\PROJECTS\GharSafe` (also on GitHub: `ZAYNINFINITY/GharSafe`). Local git: `main` = stable base; `matlab-engine` = MATLAB work; `webapp` = Phase 5 web work. No commits/push/merge/deploy beyond what was explicitly requested.

## 2. Current phase / status (evidence-based)

| Item | Status | Evidence |
|---|---|---|
| Contract v2.1 + schema 2020-12 | Written | `docs/contract.md`, `docs/schema.json` |
| Numerical foundation | Implemented; MATLAB-tested | Full MATLAB Online suite passed 195/195 on 2026-12-18; note local legacy-helper edits are not yet synced/tested. |
| Water + Medication | Implemented; MATLAB-tested | Current Drive runs passed Water 33/33 and Medication 19/19; Water exact-grid/equality check was fixed and rerun. |
| Indoor CO + Cooking Oil | Implemented; MATLAB-tested | Student 2 group passed 14/14 within the latest full suite. |
| Four-scenario assembly and JSON export | Implemented; genuine MATLAB export validated | `runAllScenarios(true)` wrote a 27,252-byte schema 2.1 file in MATLAB Drive; `validateExport` returned valid with 0 issues. Local JSON transfer remains pending. |
| Read-only web dashboard | Implemented; build passes | Local `npm run build` and `npm run check-results` pass, but the latter sees no local JSON. Genuine-data ready state is unverified. |
| One-click MATLAB runner and local sync bridge | Runner verified in MATLAB Online; bridge implemented, transfer blocked | `GharSafe` ran twice and generated changed export timestamps. The local watcher validates and atomically copies the exact source bytes, but no local MATLAB Drive sync root is available to verify a successful copy. |
| Water/Medication menu configuration | Implemented; included in MATLAB suite | `testApplicationConfig` is registered in the current Drive suite; the full run passed. |
| Legacy MATLAB helper functions | Implemented locally; MATLAB test pending | `testLabManualFunctions` covers the new wrappers but has not been synced or run in MATLAB. |
| Final MATLAB/web end-to-end verification | **PARTIALLY VERIFIED / PENDING** | MATLAB computation/export is verified in Drive; local JSON transfer and dashboard ready-state verification remain. |

**Latest verified checks:** MATLAB Online full suite 195/195, separate Water 33/33, Medication 19/19, Student 2 14/14; fresh genuine export validated with zero issues. Local web build and results check pass only in the expected missing-results mode. Do not treat the latest MATLAB run as verification of local legacy-helper edits that were made afterward.

## 3. Approved scope (do not expand without approval)
- 4 scenarios: **Water** (two submodels: volume + chlorine), **Medication** (educational simulation, bolus elimination + dose event), **Indoor CO**, **Cooking Oil** (constant-source linear model).
- Models (contract): water volume `dV/dt = Qin - Qout`; water chlorine / oil quality-decay form / medication elimination `dX/dt = -kX` (S=0 cases); CO and oil `dX/dt = S - kX` (constant source, has `k==0` limit branch). Exact/analytical solutions required for comparison per contract §11.7 / Step 2.
- Methods: ODE Euler/Heun(RK2)/RK4; integration Composite Trapezoidal + Simpson 1/3; root finding Bisection + Newton-Raphson; error analysis abs/rel/% + summary. `ode45`/`trapz` only as test references (contract §1).
- No new scenarios, no changed equations/thresholds/assumptions without approval. Medication is educational only.

## 4. Actual folder structure (what exists now)

```text
GharSafe/
├─ .gitignore                     # node_modules/, dist/, *.tsbuildinfo
├─ docs/
│  ├─ contract.md                 # v2.1, source of truth for meaning/decisions
│  ├─ schema.json                 # JSON Schema 2020-12 (export shape)
│  ├─ HANDOFF.md                  # this file
│  ├─ DEVELOPMENT_LOG.md
│  └─ Group8_GharSafe_Proposal.docx
├─ matlab/
│  ├─ setupPath.m
│  ├─ GharSafe.m                  # skeleton
│  ├─ runModule.m                 # skeleton
│  ├─ solveODE.m                  # skeleton
│  ├─ diffRate.m                  # skeleton (deferred/out of graded scope)
│  ├─ errorMetrics.m              # skeleton (old; Step 1 uses analysis/*)
│  ├─ exportResults.m             # Step 12 pipeline (validate+sanitize+atomic write)
│  ├─ exposure.m                  # skeleton
│  ├─ pWater.m / pMedicine.m / pCO.m / pOil.m / rootThreshold.m  # skeletons
│  ├─ analysis/
│  │  ├─ calculateError.m         # DONE Step 1
│  │  └─ errorSummary.m           # DONE Step 1
│  ├─ shared/
│  │  └─ uniformGrid.m            # DONE Step 1
│  ├─ scenarios/
│  │  ├─ readWaterParams.m        # Water validation boundary
│  │  ├─ classifyInitial.m       # shared initial-risk classification
│  │  ├─ waterVolume.m            # Water volume submodel
│  │  └─ waterChlorine.m          # Water chlorine submodel
│  └─ tests/
│     ├─ ghCheck.m / ghClose.m / runAllTests.m
│     ├─ testUniformGrid.m
│     ├─ testCalculateError.m
│     ├─ testSolverFoundation.m   # 30 checks
│     ├─ testWaterModule.m        # 28 checks
│     ├─ validateExport.m         # Step 12 invariant/C16 validator
│     └─ testExportPipeline.m     # synthetic export-pipeline tests
└─ web/                           # Phase 5 presentation layer only
   ├─ eslint.config.mjs           # type-aware contract lint
   ├─ eslint-rules/
   │  └─ contract-rules.mjs      # no-contract-math / no-risk-recompute / no-brand-assertion
   ├─ scripts/
   │  ├─ sync-contract.mjs
   │  ├─ gen-types.mjs            # generates results + branded types
   │  ├─ check-results.mjs        # Ajv + invariants gate
   │  ├─ check-no-math.mjs        # ESLint runner
   │  └─ no-math-allowlist.mjs    # reviewed exceptions (currently empty)
   ├─ public/data/                # results.json goes here when MATLAB exports it
   └─ src/
      ├─ app/ components/ pages/ data/
      └─ contract/
         ├─ schema.json           # synced copy of docs/schema.json
         ├─ results.generated.ts  # structure only (plain number)
         ├─ branded.generated.ts  # ContractNumber-branded view
         ├─ invariants.js/.d.ts   # JSON-Schema-external checks
         └─ parseResults.ts       # single validation/brand boundary
```

The planned-versus-created note from the original project skeleton is superseded by the current resume section and status table above. The CP-1 numerical folders and scenario/export implementation are present; do not treat this historical tree as a current file inventory.

## 5. Simple MATLAB architecture (keep it easy)
- One small function per job; no deep class hierarchy.
- Inputs: scenario params struct (`pWater/pMedicine/pCO/pOil` style) + method choice + step/time settings.
- Flow: `GharSafe.m` -> `runAllScenarios(true)` -> scenario calculations and validation -> print final MATLAB results -> export genuine JSON. The local watcher can bridge a Connector-synced export into the web app; it does not calculate or alter numerical results.
- MATLAB is the only numerical engine. Web only reads exported JSON; it never recomputes numbers.

## 5A. Verified Water module (Phase 3 implementation)

- **Runtime evidence:** MATLAB Online R2026b Update 2, 2026-12-16. The complete `runAllTests` run passed **106/106 checks, 0 failed**, with `summary.ok = 1`. The `waterModule` group passed **28/28**. Diary: `water_module_tests.txt` in `/MATLAB Drive/GharSafe/matlab/`.
- **Files added:** `matlab/scenarios/readWaterParams.m`, `classifyInitial.m`, `waterVolume.m`, `waterChlorine.m`, and `matlab/tests/testWaterModule.m`. `matlab/tests/runAllTests.m` registers the `waterModule` group alongside the four existing groups.
- **Volume model:** `dV/dt = Qin - Qout`; constant derivative, with exact series and Euler/Heun/RK4 comparisons.
- **Chlorine model:** `dR/dt = -kR`; exact exponential series and Euler/Heun/RK4 comparisons.
- **Threshold reporting limitation:** these Water functions report an explicitly labelled **analytic** crossing from the closed-form solution. They do not implement the contract `thresholdBlock`, Bisection/Newton root finding, or `resolveThreshold`; those remain pending.
- **Parameters:** caller-supplied; no physical/cited parameter values were invented. The parameter reader validates finite real scalar inputs and direction.
- **Not done:** no Medication, Indoor CO, or Cooking Oil scenario runner; no genuine all-four-scenario `resultsAll`; no real `results.json`.

## 5B. Phase C final audit (Student 1 illustrative demos)

**Boundary:** Phase C is a UI-preview layer only. Every preview is labelled `DEMO / illustrative`, is produced by plain TypeScript demo adapters, and is never shaped like a contract result. It does not call MATLAB, does not read `results.json`, does not use `ResultsContext`/`parseResults`/Ajv, and does not enter genuine export logic. Genuine section 5 of each scenario page still shows the honest unavailable state because `web/public/data/results.json` is absent.

### Implementation files (Phase C)

**New (5):**
- `web/src/demo/scenarios/shared/previewGrid.ts`
- `web/src/demo/scenarios/water/waterIllustrative.ts`
- `web/src/demo/scenarios/water/waterAdapter.ts`
- `web/src/demo/scenarios/medication/medicationIllustrative.ts`
- `web/src/demo/scenarios/medication/medicationAdapter.ts`

**Modified (6):**
- `web/src/demo/types.ts` — additive `DemoSeries.xLabel?`, `DemoSeries.yLabel?`, `DemoResult.warning?`
- `web/src/demo/DemoResultsPanel.tsx` — per-series axis labels and `Model limitation` notice
- `web/src/demo/index.ts` — adapter/type exports
- `web/src/components/scenario/ScenarioTemplate.tsx` — optional `demoPreview` slot as section `4a`
- `web/src/pages/WaterPage.tsx` — Water `DemoInputPanel` wiring
- `web/src/pages/MedicationPage.tsx` — Medication `DemoInputPanel` wiring

**Temporary harness files:** `web/verify-phase-c.html` and `web/src/verify-phase-c.tsx` were created for checkpoint browser checks and removed; glob check confirms both are absent. No `results.json` was created.

### Source-level verification evidence (this audit)

- **Water formulas:** volume `V(t)=V0+(Qin-Qout)*(t-t0)`, chlorine `R(t)=R0*exp(-k*(t-t0))`; sample comparison is `<=` for `below` and `>=` for `above` (`waterIllustrative.ts` lines 23–40, 84–93).
- **Water defaults:** `V(0)=100`, `V(24)=28`, first matching volume sample `t=20 h`; `R(24)=0.17592835455642017` (display `0.1759`), first matching chlorine sample `t=12 h`. Flipping direction to `above` makes both first matches `t=0 h`. Neutral headers `Comparison direction` / `Comparison met?`; no status tones or Safe/Risky/Unsafe labels in demo output.
- **Negative volume:** raw values are preserved, never clamped. With `V0=10, Qin=0, Qout=5, h=1`, samples are `[10, 5, 0, -5, -10, -15, -20]` and `V(6)=-20`; `hasNegativeVolume` sets the `Model limitation` warning in `DemoResultsPanel`.
- **Medication formulas:** normal `C(t)=C0*exp(-k*(t-t0))`; extra event uses direct ΔC superposition `C(t)+ΔC*exp(-k*(t-eventTime))`; no mg conversion (`medicationIllustrative.ts` lines 139–155, 275–278).
- **Medication defaults:** normal `C(24)=0.09071795328941247` (display `0.0907`); extra-event `C(24)=0.19166621228674016` (display `0.1917`, matches `exp(-2.4)+0.5*exp(-1.6)`); first matching samples are `t=10 h` normal and `t=18 h` with the event. `above` flips both to `t=0 h`.
- **Non-grid event at 7.5 h with `h=2`:** normal series contains the exact point `x=7.5, y=0.4723665527410147`; before-event series ends at `(7.5, 0.4723665527410147)`, after-event series starts at `(7.5, 0.9723665527410147)` and continues at `(8, 0.9249436763675786)`. The two series have distinct ids and labels, so no line is interpolated across the jump. The event table states `Exact event time; not snapped to preview grid`.
- **Validation/state:** shared grid validation rejects `t1<=t0`, non-positive/non-divisible `h`, and more than 500 steps; adapters reject blank/half-filled event pairs, event time outside `(t0,t1]`, negative jump, non-positive initial/reference values, and negative decay. `useDemoState.submit()` marks all fields touched and clears any stale result on failed submit; editing a ready preview clears it; `reset()` restores exact defaults with empty `touched`/`errors`, `status='idle'`, `result=null`.
- **Isolation greps:** no runtime imports of `../contract`, branded types, `ResultsContext`, `useResults`, `parseResults`, Ajv, `schema.json`, `results.json`, or `exportResults` in `web/src/demo`; scenario greps found no `Euler`, `Heun`, `RK4`, `bisection`, `Newton`, `resolveThreshold`, `Safe`, `Risky`, `Unsafe`, or `Risk direction`. Grep matches for `results.json`/`parseResults` are only explanatory comments/notes saying the demo does **not** use them. Demo package imports appear only in `WaterPage.tsx` and `MedicationPage.tsx`.
- **Prior browser QA (recorded in the implementation session, not re-run in this read-only audit):** `/water` and `/medication` were checked at `1440x900`, `768x1024`, `375x812`; section `4a` appears before section `5`, genuine section remains `Results unavailable`, no horizontal overflow, controls are labelled, skip link and Enter submit work.
- **Final commands run in this audit:** `npm run build` → PASS (`generated types are up to date`, `Contract math check passed`, `No public/data/results.json found. Honest unavailable state is expected.`, `✓ 953 modules transformed`, CSS `15.35 kB`, JS `836.26 kB` / gzip `244.65 kB`, `✓ built in 6.25s`; only the pre-existing `>500 kB` chunk warning). `npm run -s check-results` → `No public/data/results.json found. Honest unavailable state is expected.`

### Complete / pending / blocked

- **Complete:** Water and Medication illustrative previews; exact non-grid event handling; neutral terminology; negative-volume model-limitation notice; validation/state behavior; demo isolation; final build and results check.
- **Pending:** genuine MATLAB scenario runners, genuine all-four-scenario `resultsAll`, real `web/public/data/results.json`, genuine ready-state runtime proof, MATLAB Online structural checks in §10, instructor approval.
- **Blocked:** genuine end-to-end results are unavailable by design until MATLAB produces them; MATLAB Online session/sign-in remains a separate prerequisite for §10 structural checks.
- **Remaining limitations:** no solver comparison, root finding, threshold contract block, mg-to-concentration conversion, clinical/operational claim, or contract-shaped output in demos. Medication preview is educational only.
- **Next recommended phase (not started):** formal Phase C sign-off, then Phase D only after fresh explicit approval. Do not begin Phase D/E/F, Phase 5.3, or MATLAB Steps 2–11 as part of this handoff.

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
- §11.9 (implemented Phase 5.1): `web/scripts/gen-types.mjs` deterministically generates `results.generated.ts` (structure/plain `number`) and `branded.generated.ts` (`ContractNumber`). Runtime branding happens only in `web/src/contract/parseResults.ts`, after Ajv 2020-12 + `ajv-formats` validation and `checkInvariants()`; `return raw as Results` is the single brand assertion. `check-no-math.mjs` runs type-aware ESLint rules for arithmetic, `Math.*`, `reduce`, risk re-computation, and brand assertions outside the boundary. Generated-type drift fails `npm run build` via `check-types`. Invariants currently enforce equal series lengths, finite values, strictly increasing time points, status/time consistency, and at most one `time == 0` risk entry; exact `t0/t1` bounds are not in schema v2.1, so that part of `validateExport.m` remains a Step 12/MATLAB-side check.

## 8. Roadmap (conceptual only — do not implement now)
1. **Step 2 (next, after approval):** `exactFirstOrder.m` + `exactFirstOrderIntegral.m` (closed forms incl. `k==0`) + `convergenceOrder.m` + tests (T-9/T-10 etc. per contract). Proves reference answers.
2. **Solver foundation:** `solveEuler/Heun/RK4` + `exactFirstOrder` are implemented and runtime-verified (30/30 in the 2026-12-16 full run). Remaining solver-related work must follow only explicitly approved steps.
3. **Step 4:** `integrateTrapezoidal/Simpson` (reject non-uniform grid); exposure/integral comparisons.
4. **Step 5/5b:** `solveBisection/NewtonRaphson` + `resolveThreshold` (single risk/firstRisk logic).
5. **Steps 6–7:** parameter structs (`params/`) with explicit provenance (`course`/`illustrative`).
6. **Water submodels:** volume + chlorine are implemented and runtime-verified (28/28); their current analytic crossing output is not the contract `thresholdBlock`. **Still pending:** Medication, CO, Oil scenario runners and contract-shaped scenario assembly (Steps 8–11).
7. **Step 12 (pipeline verified):** `exportResults.m` + `validateExport.m` (atomic write, NaN->null, C16 rule, status-provenance audit) — `exportPipeline` 14/14 PASS in the MATLAB Online 2026-12-16 run. **Still pending:** genuine all-four-scenario outputs to feed export and end-to-end `results.json` generation.
8. **Step 13:** `GharSafe.m` menu wiring; **Step 14:** final MATLAB verification.
9. **Phase 5.1 (done):** `web/` presentation scaffold, generated/branded contract types, single `parseResults` boundary, Ajv + invariants, no-contract-math lint. **Still pending:** real MATLAB `results.json` (Step 12 pipeline verified; genuine scenario results still missing) and approved Phase 5 chart/table presentation components. No JS numerical logic.

## 9. Exact next authorized action

1. Sync the exact current MATLAB tree into MATLAB Online, avoiding stale Drive copies.
2. Run the full suite and the separate Water, Medication, Student 2, and application-config tests; fix only failures reproduced on the current source.
3. Generate and validate genuine four-scenario output with `runAllScenarios(true)`.
4. Transfer the exact MATLAB-generated JSON to `web/public/data/results.json`; do not reconstruct or fabricate it.
5. Rerun web build/results validation and verify ready-state dashboard display.
6. Record actual test/export/browser evidence here and in the development log. Preserve all existing changes; do not commit, push, merge, or deploy.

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

Not yet recorded. MATLAB Online runtime tests have since run successfully, but the separate structural checks above (including duplicate-path and byte checks) still need actual command output before they can be marked complete.

## 11. Hard restrictions
- The latest `PRIMARY AGENT RESUME POINT` and final-submission instructions supersede the earlier phase gates recorded in this historical handoff.
- MATLAB remains the numerical source of truth; JavaScript must not calculate scenario results, and no fabricated result may enter the genuine results path.
- Do not redesign the dashboard or expand the project beyond the four existing scenarios and verification tasks.
- Preserve existing CP-1/CP-2 implementation and test fixes; edit only demonstrated defects and keep changes surgical.
- Do not invent verification results.
- Do not commit, push, merge, reset, stash, or deploy.
