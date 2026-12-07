# GharSafe — Development Log

Chronological. No fictional progress; proposed work is not marked completed.

## 2026-12-07 — Contract corrections + handoff (docs only)

- **What changed:** Fixed the three requested contract issues and added handoff docs.
  - §2 folder tree: `matlab/` rendered as a root-level sibling (`├─`) and the `web/` tree indented so every child is visually under `web/` (re-indented `tests/` block + `web/` children). Also listed `HANDOFF.md`/`DEVELOPMENT_LOG.md` in the docs tree.
  - §11.7 expm1 explanation: separated **state-solution stability** (direct form, stable for small `k*t`, no `expm1` rewrite) from **integral cancellation**. Stated the cancellation-sensitive factor is `(1-exp(-k*T))/k`, multiplied by `(X0-S/k)` (NOT by time), evaluated as `-expm1(-k*T)/k`; kept exact `k==0` branches for both state and integral. No model change.
  - §11.9 ContractNumber branding: explained that `json-schema-to-typescript` gives structure/plain `number` only; Ajv validates but does NOT brand and leaves parsed JSON as `unknown`. Added the explicit single boundary `parseResults(raw: unknown): Results` (Ajv + invariants, then one controlled `return raw as Results`) as the only mint point, plus a lint rule banning `as`-to-branded outside it. Marked as **spec only, not implemented** (`web/` not created).
- **Files changed:** `docs/contract.md`, `docs/HANDOFF.md` (new), `docs/DEVELOPMENT_LOG.md` (new).
- **Reason:** make the contract accurate and give a fresh session a reliable handoff.
- **Verification performed:** structural/read checks on `docs/contract.md` (fence balance = 14 markers/7 blocks OK; no stray diff `-     ` lines; §2 lead-space inspection shows `web/` children nested under `web/`; §11.7/§11.9 text reviewed against the actual formulas). Repo mtime sweep: only `docs/contract.md`, `docs/HANDOFF.md`, `docs/DEVELOPMENT_LOG.md` changed.
- **Actual result:** corrections applied in contract; handoff created. No MATLAB code touched.
- **Tests:** none run (no code changed). Existing Step 1 evidence remains 34/34 PASS (see below) — not re-run.
- **Approval:** user explicitly requested these doc corrections + handoff + the GitHub push/branch setup.

## 2026-12-06 — Phase 3 Step 1 implemented + verified in MATLAB Online (recorded from evidence)

- **What changed (earlier session):** implemented `matlab/shared/uniformGrid.m`, `matlab/analysis/calculateError.m`, `matlab/analysis/errorSummary.m`, and tests `testUniformGrid.m` (13 checks) / `testCalculateError.m` (21 checks) / harness. Uploaded to MATLAB Drive and executed.
- **Files (Step 1 core):** `matlab/shared/uniformGrid.m`, `matlab/analysis/calculateError.m`, `matlab/analysis/errorSummary.m`, `matlab/tests/*`, `matlab/setupPath.m`, plus contract/schema.
- **Verification performed:** actual MATLAB Online execution (`runAllTests`) + diary.
- **Actual result:** `SUMMARY: 34/34 checks passed, 0 failed` / `RESULT: ALL IMPLEMENTED TESTS PASSED`. Evidence: `/MATLAB Drive/GharSafe/matlab/step1_results.txt` (1,928 bytes) and local copy `C:\Users\user\AppData\Local\Temp\opencode\step1_results_from_MATLAB_Online.txt`.
- **Approval:** user directed Step 1 implementation/run.

## 2026-12-07 — Deployed-structure verification (MATLAB Online)

- **Status:** **BLOCKED (not run).** MATLAB Online session is logged out (Chrome for Testing shows "Welcome to MATLAB / Sign in"); no auth bypass attempted.
- **Checks still required after sign-in:** confirm `shared/uniformGrid.m`, `analysis/calculateError.m`, `analysis/errorSummary.m` exist; confirm NO duplicate `uniformGrid.m` / `calculateError.m` in `matlab/` root; run `which('uniformGrid','-all')` and `which('calculateError','-all')`; confirm `tests/testUniformGrid.m` is 3461 bytes; confirm `step1_results.txt` still present. Record real outputs.
- **Note:** test execution (34/34) is already verified; this is a separate structural check. No results fabricated.
