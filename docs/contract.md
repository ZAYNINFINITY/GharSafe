# GharSafe — Numerical Contract v2.1

Status: **Phase 3 in progress**. Step 0 (schema + contract) and Step 1 (grid,
error analysis, tests) are implemented. Steps 2–14 are not.
Instructor approval of the project is still **PROPOSED**, not confirmed.

This file is the single source of truth for file layout, function signatures,
the grid policy, the error API, the threshold/risk semantics and the JSON
export. Code and JSON must both follow it; if one drifts, the JSON schema
`docs/schema.json` wins for shape and this file wins for meaning.

---

## 1. Scope and non-negotiables

- MATLAB is the **only** numerical engine. No ODE, integration or root-finding
  result may be produced or recomputed in JavaScript.
- Base MATLAB only: no toolboxes, no App Designer, no `uifigure`.
  `ode45` and `trapz` may appear **only inside tests** as reference values.
- Every published number must be traceable to a MATLAB function call.
- Illustrative parameters must be labelled as assumptions; no fabricated
  citations, no invented medical or toxicological thresholds.
- Compatibility target: MATLAB Online and desktop MATLAB (R2019b or newer).

---

## 2. Folder layout

```
GharSafe/
├─ .gitignore
├─ docs/
│  ├─ schema.json                 # JSON Schema 2020-12, export contract
│  ├─ contract.md                 # this file
│  ├─ HANDOFF.md                  # session handoff: status, roadmap, next action
│  ├─ DEVELOPMENT_LOG.md          # chronological change log
│  └─ Group8_GharSafe_Proposal.docx
├─ matlab/
│  ├─ setupPath.m                 # addpath(genpath(...))
│  ├─ shared/
│  │  ├─ uniformGrid.m            # DONE (Step 1)
│  │  └─ resolveThreshold.m       # Step 5b
│  ├─ analysis/
│  │  ├─ calculateError.m         # DONE (Step 1)
│  │  ├─ errorSummary.m           # DONE (Step 1)
│  │  └─ convergenceOrder.m       # Step 1b
│  ├─ ode/
│  │  ├─ exactFirstOrder.m        # Step 2
│  │  ├─ exactFirstOrderIntegral.m# Step 2
│  │  ├─ solveEuler.m             # Step 3
│  │  ├─ solveHeun.m              # Step 3
│  │  └─ solveRK4.m               # Step 3
│  ├─ integration/
│  │  ├─ integrateTrapezoidal.m   # Step 4
│  │  └─ integrateSimpson.m       # Step 4
│  ├─ rootfinding/
│  │  ├─ solveBisection.m         # Step 5
│  │  └─ solveNewtonRaphson.m     # Step 5
│  ├─ params/                     # Steps 6–7
│  ├─ scenarios/                  # Steps 8–11
│  ├─ exportResults.m             # Step 12
│  ├─ GharSafe.m                  # Step 13
│  └─ tests/
│     ├─ runAllTests.m            # Step 1 entry point (grows every step)
│     └─ validateExport.m         # Step 12
└─ web/                           # Phase 5 — created only after this contract is approved
   ├─ index.html
   ├─ package.json
   ├─ vite.config.ts
   ├─ public/
   │  └─ data/
   │     └─ results.json          # MATLAB output, copied verbatim, never hand-edited
   ├─ scripts/
   │  ├─ sync-contract.mjs        # copies docs/schema.json into src/contract/
   │  ├─ check-results.mjs        # Ajv gate: build fails on a contract violation
   │  └─ check-no-math.mjs        # lint: no arithmetic on contract-derived numbers (§11.9)
   └─ src/
      ├─ app/                     # shell: header, nav, provenance bar, footer
      ├─ contract/                # generated copy of docs/schema.json + branded types + validator
      ├─ data/                    # fetch + validate + provider
      ├─ pages/                   # dashboard, water, medication, co, oil, about
      ├─ components/              # layout, primitives, charts, analysis, threshold, scenario
      ├─ format/                  # display-only number/date formatting
      └─ theme/                   # chart palette tokens
```

`web/` is a **root-level sibling** of `docs/` and `matlab/`, and belongs to
Phase 5. It is **non-numerical**: every number it renders originates in
`results.json`, written by `exportResults.m`. It never computes, interpolates,
integrates, differentiates, or re-derives one value from another; it may only
format, sort, filter, toggle series and switch between chart and table view (§11).
`web/src/contract/schema.json` is a generated copy of `docs/schema.json` and is
never edited by hand; if copy and original differ, the build fails.
Nothing under `web/` changes a Phase 3 or Phase 4 step, and MATLAB remains the
only numerical engine.

The original skeleton files (`pWater.m`, `pMedicine.m`, `pOil.m`, `solveODE.m`,
`rootThreshold.m`, `exposure.m`, `errorMetrics.m`, `runModule.m`, `diffRate.m`)
are **preserved untouched** until their replacements pass the full suite.
Nothing is deleted in Phase 3 without separate approval.

---

## 3. Grid policy (approved: strict uniform, reject mismatch)

```
uniformGrid(t0, t1, h, relTol=1e-9) -> [t, nSteps, hEff]
```

- `nSteps = round((t1-t0)/h)`; the span must divide by `h` within
  `relTol*max(1,|span|)`, otherwise **`GharSafe:gridMismatch`** is thrown and no
  grid is built. The message suggests `h = span/n` and `h = span/(n+1)`.
- The grid is built with `linspace`, so spacing is exactly uniform and the
  endpoints are exact. `hEff = span/nSteps` is what gets reported in JSON.
- `MAX_STEPS = 1e7` — larger requests throw `GharSafe:stepCountTooLarge`.
- Validation errors: `invalidSpan` (non-finite, `t1 <= t0`), `invalidStep`
  (non-finite, `h <= 0`, `h > span`), `invalidRelTol`.
- Scenario parameters choose `tEnd` as an exact multiple of `h`.
- Medication segments use `nSeg = max(1, round(segLen/h))` and
  `hSeg = segLen/nSeg`, so each segment's own grid divides exactly. `hSeg` is
  exported per segment; the global `h` is only a target.

Integration must also **reject** non-uniform input vectors
(`GharSafe:nonUniformGrid`, Step 4).

---

## 4. Error analysis

```
[Ea, Er, Ep] = calculateError(num, ref)
s            = errorSummary(num, ref)
```

- Element-wise: `Ea = |num-ref|`, `Er = Ea./|ref|`, `Ep = 100*Er`.
- Scalars and equal-size arrays; a scalar reference broadcasts; a genuine size
  clash throws `GharSafe:sizeMismatch`; non-real input throws
  `GharSafe:invalidInput`.
- `ref == 0` gives `Er = Ep = NaN` for that element. Never divide by zero,
  never substitute `eps`.
- `errorSummary` fields: `maxAbsErr`, `maxRelErr`, `rmsErr`, `finalAbsErr`,
  `zeroRefCount`, `nPoints`. Aggregates ignore NaN; a metric with no defined
  value stays NaN (exported as `null`).
- JSON stores summaries only, not full error arrays; error-vs-step-size plots
  come from `stepStudy`.

---

## 5. Threshold and risk semantics

**Risk predicate** (one definition, used everywhere):

| `direction` | risk when |
|---|---|
| `below` | `value <= threshold` (low is bad) |
| `above` | `value >= threshold` (high is bad) |

Every scenario/submodel emits one `threshold` block:

```
threshold.threshold   reference value
threshold.value0      state at t0
threshold.direction   'below' | 'above'
threshold.initial     state at t0, evaluated once
threshold.future      crossings strictly after t0
threshold.firstRisk   earliest moment the risk predicate holds
```

Rules:

1. `initial.state` ∈ `unsafe | at_threshold | safe`. Equality is its own state
   **and** counts as risk (`risk = true`, `tRisk = 0`).
2. An already-risky start is **never** reported as `no_crossing`. It is
   `firstRisk.status = 'initial'`, `source = 'initial'`, `time = 0`.
3. `future` is direction-agnostic: it may report a crossing in the safe
   direction (recovery), e.g. a refilling tank or a decaying concentration.
   `crossingDir` records `up`/`down`.
4. **Duplicate guard:** continuous root search runs on `(t0, t1]`. When
   `|value(t0) - threshold| <= thresholdTol` the first bracket edge moves to
   `t0 + hEff`, so an initial equality is never handed to the root finders and
   cannot appear twice.
5. `firstRisk` precedence: `initial` → earliest risk-direction `continuous` →
   risk-direction `event` → `no_crossing`. Exactly one entry.
6. `event` exists only for medication bolus jumps:
   `status = 'event_crossing'`, exact dose time, `before`/`after`/`deltaC`.

`resolveThreshold.m` (Step 5b) is the single implementation of this logic and
is called by every scenario runner.

---

## 6. Root finding (Step 5)

```
[tStar, iter, history, status, residual] = solveBisection(f, a, b, tol, maxIter)
[tStar, iter, history, status, residual] = solveNewtonRaphson(f, df, x0, tol, maxIter)
```

- Statuses: `found`, `no_crossing`, `bad_bracket`, `derivative_zero`,
  `max_iter`, `non_finite`, `diverged`.
- Endpoint roots (`|f(a)| <= tol`) return `iter = 0`, `tStar = a`.
- Non-finite `f` or `df` raises the `non_finite` status, never a crash.
- Newton divergence: `|x| > 1e12` or five consecutive growing steps.
- `tStar = NaN`, `residual = NaN` unless `status = 'found'`.

---

## 7. Export contract (Step 12)

- File: `results.json`, written by `exportResults.m`, atomic write
  (`*.tmp` then `movefile`).
- `meta.generatedAt` is produced by
  `datetime('now','TimeZone','UTC','Format','yyyy-MM-dd''T''HH:mm:ss''Z''')` —
  RFC 3339 `date-time`, UTC (`2026-12-07T02:14:07Z`). Never a literal; checked
  as `date-time` by `ajv-formats` (§11.2).
- `meta.schemaVersion = "2.1"`, `meta.matlabVersion = version`, `meta.simulated = true`.
- Every scenario always present: `water`, `medication`, `co`, `oil`.
- `null` = not computed. The label shown for a null follows that field's
  semantics (§11.4); a null is never rendered as `0`, never filled from another
  field, and is not uniformly called "pending".
- NaN/Inf are sanitised to `null` before encoding; the file must never contain
  a NaN token.
- `docs/schema.json` is the structural spec. `tests/validateExport.m` enforces
  the rules JSON Schema cannot express (equal series lengths, status/time
  consistency, `t` inside `[t0, t1]`, at most one `time == 0` risk entry).

---

## 8. Test matrix

Implemented now (Step 1):

| ID | Target | Status |
|---|---|---|
| T-25 | `uniformGrid` rejects span/h mismatch, message suggests 0.25 | implemented |
| T-26 | `uniformGrid(0,1,0.25)` → `n=4`, `hEff=0.25`, exact endpoints | implemented |
| T-10 | `calculateError(3.14, pi)` scalar metrics | implemented |
| T-11 | zero reference → `Er = Ep = NaN`, no crash | implemented |
| T-25b | vector case `[1 2 3]` vs `[1 0 2]` | implemented |
| T-42 | `errorSummary` with all-relative-error undefined | implemented |

Plus edge cases: negative time origin, `t1 <= t0`, `h <= 0`, `h > span`,
non-finite inputs, oversized step count, size mismatch, shape preservation,
empty series, non-real input.

Planned (later steps): T-1…T-9, T-12…T-24, T-27…T-41 as listed in the approved
Phase 2 plan. Total target: 37 tests.

---

## 9. Running the tests (MATLAB Online)

1. Open <https://matlab.mathworks.com> and sign in.
2. In **MATLAB Drive**, create a folder `GharSafe` and upload this repository
   (keep the `matlab/` subfolders; folder upload preserves structure).
3. In the MATLAB Command Window:

```matlab
cd('~/MATLAB Drive/GharSafe/matlab')
setupPath
diary('step1_results.txt')
runAllTests
diary off
```

4. Download `step1_results.txt` and keep it as evidence for the report.

A run is only reported as PASS when this output exists. Otherwise the status is
**NOT RUN**, regardless of how the code looks.

---

## 10. Ownership and deferred items

| Area | Owner |
|---|---|
| Water + Medication, Euler/Heun/RK4, root finding, error analysis | Zain Ul Abideen |
| CO + Oil, Trapezoidal/Simpson, root finding, error analysis | Fazeel Ahmad Alvi |
| Shared: menu, export, testing, schema, report, viva | Both |
| App shell, data layer, charts (Phase 5) | OpenCode |
| `ScenarioScene` animations (deferred, props-driven contract later) | Claude |

Deferred: differentiation (`diffRate.m` kept, out of graded scope), mobile/PWA
companion. Git: `init` done; **no commit, push, merge or deploy** without
explicit approval.

---

## 11. Web app (Phase 5)

### 11.1 Scope and non-negotiables

- MATLAB is the only numerical engine. The app reads `results.json`; it never
  computes, interpolates, integrates, differentiates, or re-derives one value
  from another.
- Allowed frontend work: formatting, sorting, filtering, series toggling,
  chart/table switching, and enum-to-label mapping.
- `web/` is a root-level sibling of `docs/` and `matlab/` (§2).
- **No frontend parameter editing and no what-if simulation.** `ParamTable` is
  read-only; there is no API, no MATLAB call and no recompute path in the browser.
- This section adds no Phase 3 or Phase 4 step and changes no existing step
  number, order, artefact or acceptance criterion.

### 11.2 Data flow and validation

- `web/public/data/results.json` is copied byte-identically from the Step 12
  export. It is never edited, merged or regenerated by hand.
- The app fetches it, then validates with `ajv` (imported from `ajv/dist/2020`)
  against the generated copy of `docs/schema.json`, with `ajv-formats` registered
  so `meta.generatedAt` is genuinely checked as RFC 3339 `date-time`.
- Structural rules the schema cannot express (equal series lengths, `t` inside
  `[t0, t1]`, no NaN token, at most one `time == 0` risk entry) are re-checked in
  the browser by generated invariants that mirror `validateExport.m`. A failure
  is fatal in both places.
- `web/scripts/check-results.mjs` runs the same validation at build time, so a
  contract-violating `results.json` cannot ship.
- `web/src/contract/schema.json` is generated from `docs/schema.json`; a
  difference fails the build. The schema is never forked.
- Phase 5 validation dependencies: `ajv` v8 (`ajv/dist/2020`), `ajv-formats`
  (required for `format` enforcement), and `json-schema-to-typescript` (dev, type
  generation). No dependency is installed by this document.

### 11.3 Status semantics and provenance (D7, C13, C16)

| status | meaning |
|---|---|
| `actual` | MATLAB output for the **course-defined** parameter set |
| `sample` | MATLAB output for **illustrative** parameters; real MATLAB numbers, never course results; always badged |
| `unavailable` | reserved; **not emitted** under the v2.1 interim policy below |

`sample` is a valid value of `$defs.scenarioStatus` in v2.1; no schema change is
needed for D7.

**C16 interim policy (Option B).** Under v2.1 an `unavailable` scenario cannot be
represented without writing numbers no computation produced, because the numeric
blocks are required and the schema is closed. Therefore:

1. `exportResults.m` publishes a new `results.json` only when **all four**
   scenarios (`water`, `medication`, `co`, `oil`) were produced successfully.
2. If any required scenario fails or is unavailable, validation fails and **no
   new `results.json` is published**; any existing file is left untouched.
3. `unavailable` remains a reserved enum value and must not be emitted under this
   policy.
4. Data-free `unavailable` scenarios are deferred to a future v2.2 schema revision
   that relaxes the required numeric blocks for `status = "unavailable"`.

Provenance is an **assertion by the exporter, audited in MATLAB**, not a property
the JSON can independently prove in v2.1:

1. The parameter configuration in `matlab/params/` (Steps 6–7) carries an explicit
   `provenance` field in MATLAB (`"course"` or `"illustrative"`).
2. `exportResults.m` sets each `status` from that field through a single mapping
   function — `course → actual`, `illustrative → sample`, not produced →
   `unavailable`. No status literal is written at a scenario call site.
3. `validateExport.m` takes **both** the results struct and the parameter
   configuration used in the same session and asserts the two agree:
   `actual ⇔ provenance == "course"`, `sample ⇔ provenance == "illustrative"`,
   and `unavailable` ⇒ the scenario carries no meaningful numeric block.
4. The web app only *displays* `status`. It never upgrades `sample` to `actual`
   and never infers a status.

A machine-readable `meta.parameterSet` field would let the JSON prove provenance
on its own. That is a v2.2 change and is **not** proposed here; until then the
JSON is not evidence of provenance, only the audited export is.

### 11.4 Null semantics (field-driven, never zero)

`null` is never rendered as `0` and never filled from another field. The label
follows the field's meaning. "pending" is reserved for the `unavailable` case,
which Option B does not emit in v2.1, so it is not a general-purpose null label.

| Field | Null means | Display |
|---|---|---|
| `errorSummary.maxAbsErr` / `maxRelErr` / `rmsErr` / `finalAbsErr` | metric undefined (all references zero, empty series) | "undefined" + reason from `zeroRefCount` / `nPoints` |
| `rootMethodResult.iterations` | method was not executed | "not run" |
| `rootMethodResult.residual` | no root / not evaluated | "not evaluated" |
| `future.tStar` | depends on `future.status` | `no_crossing` → "no crossing in (t0, t1]"; `bad_bracket` → "no bracket"; `max_iter`/`diverged`/`non_finite` → "search failed"; `derivative_zero` → "flat at start" |
| `future.crossingDir` | no crossing recorded | arrow omitted, no placeholder text |
| `continuousCrossing.bracket` | bracket unavailable | shown only when `status = "found"` |
| `continuousCrossing.segment` | crossing not tied to a segment | row omitted |
| `firstRisk.time` | `initial` → 0 by §5 (enforced by `validateExport.m`); `no_crossing` → no risk in window | status-driven label, never 0 for `no_crossing` |
| `eventCrossing.time` / `before` / `after` / `deltaC` | `status = "no_crossing"` | event card shows "no bolus crossing"; fields hidden |
| `stepStudyEntry.*Err` | error undefined at that `h` | point omitted from chart; table cell "undefined" |
| `integration.exact` | closed form not exported | "not exported"; CO/oil must not hit this after §11.7 |
| `series.euler` / `heun` / `rk4` (key absent, not null) | series not exported | legend omits it; caption lists what was not exported |

### 11.5 Charts and threshold rendering

- Charts plot `series.*` exactly as exported: no smoothing, no resampling, no
  interpolation, no derived error series.
- `threshold.direction` is **canonical**; `waterModelBlock.direction` is
  informational only and must not drive risk styling (C6).
- When `firstRisk.status = "no_crossing"` but `future.status` is a failure
  (`max_iter`, `diverged`, `non_finite`), the UI reports a **failed search**, not
  a proven absence of crossing (C4).
- Risk styling reads `initial.state`, `initial.risk` and `firstRisk`; the app
  never compares `value0` against `threshold` to decide risk.
- `errorSummary` rows may exist for a method whose series is absent; the table
  shows the row and the chart simply has no line (C8).
- `stepStudy` charts exist only for water: `medicationRun` and
  `integrationScenario` export no `stepStudy`, so no error-vs-step-size chart is
  drawn there (C10, D6).
- `stepStudy` entries with null errors produce no point; null is never plotted as
  zero (C12).
- Scenario registry extensibility is scoped to the v2.1 scenario set; adding a
  scenario requires a new `schemaVersion` because the schema is closed (C9).

### 11.6 Solver, dose and segment tables (D5, C5)

- Solver tables show `iterations`, `status`, `residual` only. Iteration histories
  are not exported and must not be drawn or invented.
- `doseIndex` indexes `doses[]` **from 0**; `sourceIndices` are **1-based**. The
  UI maps them explicitly and never assumes a shared base.
- Segment tables show `t0`, `t1`, `hSeg`, `Xstart`, `Xend` as exported; `hSeg` is
  never recomputed, and no global `h` is inferred for medication.
- `mergedCount > 1` on a dose renders a "N doses merged" badge;
  `simpson.adjusted = true` renders an "interval count adjusted to even" badge.

### 11.7 Export prerequisites the UI depends on (C7, C14)

- Both CO and Oil use the constant-source linear model `dX/dt = S - kX` with
  `X(0) = X0`, which has an analytic solution, so `series.exact` is populated
  from a closed form in every case:
  `k ~= 0` → `X(t) = S/k + (X0 - S/k)*exp(-k*t)`;
  `k == 0` → `X(t) = X0 + S*t` (exact branch, never a division by zero).
  The analytic integral is
  `∫₀ᵀ X dt = (S/k)*T + (X0 - S/k)*(1 - exp(-k*T))/k` for `k ~= 0`, with
  `X0*T + S*T²/2` at `k == 0` (exact branch).
- **State solution stability.** The state form above is evaluated directly and is
  numerically stable for small `k*t`: `exp(-k*t)` is close to 1 (exactly
  representable) and no subtraction of nearly equal numbers occurs. No `expm1`
  rewrite is needed for the state solution as written.
- **Integral cancellation.** The cancellation-sensitive expression is the
  integral factor `(1 - exp(-k*T))/k`, and in
  `(X0 - S/k)*(1 - exp(-k*T))/k` it is multiplied by `(X0 - S/k)` — **not** by
  time. For small `k*T` the numerator `1 - exp(-k*T)` loses precision, so it is
  evaluated as `-expm1(-k*T)`, i.e.
  `(1 - exp(-k*T))/k = -expm1(-k*T)/k`. The `k == 0` branch
  (`X0*T + S*T²/2`) is exact and never reaches the `expm1` path.
- No schema change is required or proposed for `series.exact`.
- `meta.generatedAt` is a UTC RFC 3339 `date-time` (§7), checked with
  `ajv-formats`.

### 11.8 Information hierarchy and disclaimer (D4, C15)

Dashboard order: `meta` provenance → scenario statuses → threshold / `firstRisk`
summary → method accuracy → interpretation. `meta.disclaimer` is shown on
**every** page (provenance bar or footer), not only on the About page.

### 11.9 No contract math in the frontend

Numerical *calculations* on contract-derived values are prohibited: arithmetic on
a value that came from `results.json`, `Math.*` on such a value, and aggregation
over contract arrays (`reduce`/sum/mean patterns).

Allowed: display formatting (`Intl.NumberFormat`, significant digits, scientific
notation), chart configuration constants (heights, stroke widths, tick counts,
animation durations), series toggling, sorting, filtering, and comparisons used
for presentation.

Enforcement is **type-aware, not literal-based**. `json-schema-to-typescript`
emits plain `number` for `"type": "number"`, so compile-time branding and runtime
branding are handled separately:

1. `gen-types.mjs` runs `json-schema-to-typescript` to produce
   `src/contract/results.generated.ts` (structure only, plain `number`). This
   file is never edited by hand.
2. A deterministic post-processing step walks that generated file (same schema
   in → same output out, checked by hash in CI) and emits
   `src/contract/branded.generated.ts`, mapping every contract numeric field to
   `ContractNumber` (`number & { readonly __contract: unique symbol }`). The
   mapping is derived from the schema paths, not written by hand.
3. Page and component code imports the branded types only. A regenerated output
   that differs from the committed file fails the build, so the brand cannot
   silently decay.

Compile-time branding is not enough on its own: Ajv validates runtime data and
returns a boolean, but it cannot change the static type of the parsed JSON, so a
validated value is still `unknown` to TypeScript. Validation alone never produces
a `ContractNumber`. Exactly one function is allowed to mint the brand:

```ts
// src/contract/parseResults.ts — the only place the brand is asserted
export function parseResults(raw: unknown): Results {
  if (!validate(raw)) throw new ContractValidationError(validate.errors);
  checkInvariants(raw);      // mirrors tests/validateExport.m
  return raw as Results;     // single controlled assertion in web/src
}
```

`validate` is the compiled Ajv validator (`ajv/dist/2020` + `ajv-formats`),
`Results` is the root type from `branded.generated.ts`, and
`ContractValidationError` carries the Ajv `instancePath`/`keyword` list.
Downstream code receives `Results` only. A lint rule bans `as` to a branded type
outside `parseResults.ts`, so a component cannot mint or widen a brand. The only
path from validated JSON to `ContractNumber` is this boundary: schema validation,
then the `validateExport.m` invariants, then one explicit assertion.

4. A custom ESLint rule with `@typescript-eslint` **type-aware** parsing flags
   binary `+ − * / % **`, compound assignment, `Math.*` calls (`log`, `exp`,
   `pow`, `sqrt`, `abs`, `min`, `max`, `round`, `floor`, `ceil`, `sign`,
   `hypot`), and `reduce`/aggregate callbacks where an operand carries the
   `ContractNumber` brand. Numeric literals outside that brand (chart, config and
   format constants) are allowed.
5. A second rule, `gharsafe/no-risk-recompute`, bans relational comparison
   between `value0`-like and `threshold`-like contract fields, because risk flags
   already exist.
6. Reviewed exceptions live in one allowlist file, one line per exception with a
   required justification; CI fails on any new violation.

**Implementation status:** none of this exists yet. `web/` has not been created,
so `parseResults.ts`, the generated brand layer and the lint rules above are
specifications, not descriptions of running code. Phase 5.1 must implement them
exactly; choosing a different mechanism requires amending this section first.

A regex over numeric literals is explicitly rejected: it flags `strokeWidth={2}`
and `h-[320px]` while missing `a * b`. `check-no-math.mjs` is the runner that
invokes ESLint with this rule set, not a text scanner.

### 11.10 Architectural constraints (recorded)

1. Dashboard wireframe values are illustrative only; no fixtures and no
   hardcoded numerical data are created anywhere in `web/`.
2. `sample` means MATLAB-generated output using illustrative parameters,
   distinct from `actual` course results (§11.3).
3. Solver tables show summaries only, never invented iteration histories.
4. No frontend parameter editing and no what-if numerical simulation (§11.1).

### 11.11 Phase 3/4 boundary and early Phase 5 authorization

Nothing in §11 reorders, renames or defers a MATLAB step. Phase 3 continues at
Step 2 (`exactFirstOrder`, `exactFirstOrderIntegral`, `convergenceOrder` + tests)
and Phase 4 remains as approved. MATLAB remains the primary numerical engine and
its algorithm implementation is student-owned.

**Narrow early-Phase-5 authorization (explicit user approval, 2026-12-07).**
Phase 5 presentation/integration scaffolding may begin before Step 12 exists,
limited to: `web/` scaffold and folder structure; React/TypeScript UI
architecture; dashboard, sidebar, navigation and the four scenario pages; design
system, responsive layout and typography; JSON schema/type/validation
integration; loading, missing, invalid and network-error states; read-only
charts, tables and provenance components; and build/frontend verification.

This authorization does **not** permit: MATLAB Step 2 implementation; Phase 4
JSON export implementation; JavaScript numerical calculations; hardcoded or
fabricated numerical results; fake MATLAB output; schema-valid numerical
fixtures; or changes to approved mathematical equations/assumptions. The Web App
is a presentation/analytics layer for MATLAB-generated output (responsive
foundation for a possible future mobile companion, not a separate native mobile
app). All numerical outputs shown by the Web App must originate from
MATLAB-generated `results.json`; until a MATLAB-generated `results.json` is
available, the Web App must display an honest unavailable/missing state. All §1
and §11.1–§11.10 restrictions remain unchanged. Phase 5 numerical-data
publication still depends on Step 12 export.

Deferred: differentiation (`diffRate.m` kept, out of graded scope), mobile/PWA
companion. Git: `init` done; **no commit, push, merge or deploy** without
explicit approval.
