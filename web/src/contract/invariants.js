// Runtime invariants that JSON Schema cannot express.
// These mirror the checks planned for matlab/tests/validateExport.m:
// equal series lengths, strictly increasing finite time points, status/time
// consistency, and at most one initial (time == 0) risk entry.
//
// This module checks structure and consistency only. It never computes a
// numerical method or derives a risk value.

const isRecord = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);
const isFiniteNumber = (v) => typeof v === 'number' && Number.isFinite(v);

function checkSeries(path, series, issues) {
  if (!isRecord(series) || !Array.isArray(series.t)) return;
  const n = series.t.length;

  for (let i = 0; i < n; i += 1) {
    if (!isFiniteNumber(series.t[i])) {
      issues.push(`${path}.t[${i}] must be a finite number`);
    }
    if (i > 0 && !(series.t[i] > series.t[i - 1])) {
      issues.push(`${path}.t[${i}] must be greater than ${path}.t[${i - 1}]`);
    }
  }

  for (const method of ['exact', 'euler', 'heun', 'rk4']) {
    const values = series[method];
    if (values === undefined) continue;
    if (!Array.isArray(values)) continue;
    if (values.length !== n) {
      issues.push(`${path}.${method} length ${values.length} must equal t length ${n}`);
    }
    for (let i = 0; i < values.length; i += 1) {
      if (!isFiniteNumber(values[i])) {
        issues.push(`${path}.${method}[${i}] must be a finite number`);
      }
    }
  }
}

function checkThreshold(path, threshold, issues, initialRiskTimes) {
  if (!isRecord(threshold)) return;

  const future = threshold.future;
  if (isRecord(future)) {
    const found = future.status === 'found';
    if (found && !isFiniteNumber(future.tStar)) {
      issues.push(`${path}.future.tStar must be a finite number when status is "found"`);
    }
    if (!found && future.tStar !== null) {
      issues.push(`${path}.future.tStar must be null when status is "${future.status}"`);
    }
  }

  const firstRisk = threshold.firstRisk;
  if (isRecord(firstRisk)) {
    if (firstRisk.time === 0) initialRiskTimes.push(path);
    if (firstRisk.status === 'initial' && firstRisk.time !== 0) {
      issues.push(`${path}.firstRisk.time must be 0 when status is "initial"`);
    }
    if (firstRisk.status === 'no_crossing' && firstRisk.time !== null) {
      issues.push(`${path}.firstRisk.time must be null when status is "no_crossing"`);
    }
    if (
      (firstRisk.status === 'found' || firstRisk.status === 'event_crossing') &&
      !isFiniteNumber(firstRisk.time)
    ) {
      issues.push(`${path}.firstRisk.time must be a finite number when status is "${firstRisk.status}"`);
    }
  }
}

function checkWater(scenario, issues, initialRiskTimes) {
  const submodels = scenario.submodels;
  if (!isRecord(submodels)) return;
  for (const id of ['volume', 'chlorine']) {
    const block = submodels[id];
    if (!isRecord(block)) continue;
    checkSeries(`/scenarios/water/submodels/${id}/series`, block.series, issues);
    checkThreshold(`/scenarios/water/submodels/${id}/threshold`, block.threshold, issues, initialRiskTimes);
  }
}

function checkMedication(scenario, issues, initialRiskTimes) {
  const runs = scenario.runs;
  if (!isRecord(runs)) return;
  for (const id of ['normal', 'extraDose']) {
    const run = runs[id];
    if (!isRecord(run)) continue;
    checkSeries(`/scenarios/medication/runs/${id}/series`, run.series, issues);
    checkThreshold(`/scenarios/medication/runs/${id}/threshold`, run.threshold, issues, initialRiskTimes);
  }
}

function checkIntegration(id, scenario, issues, initialRiskTimes) {
  checkSeries(`/scenarios/${id}/series`, scenario.series, issues);
  checkThreshold(`/scenarios/${id}/threshold`, scenario.threshold, issues, initialRiskTimes);
}

function checkAllNumbersFinite(value, path, issues) {
  if (typeof value === 'number') {
    if (!Number.isFinite(value)) issues.push(`${path} must be a finite number`);
    return;
  }
  if (Array.isArray(value)) {
    for (let i = 0; i < value.length; i += 1) {
      checkAllNumbersFinite(value[i], `${path}[${i}]`, issues);
    }
    return;
  }
  if (isRecord(value)) {
    for (const [key, child] of Object.entries(value)) {
      checkAllNumbersFinite(child, `${path}/${key}`, issues);
    }
  }
}

/**
 * @param {unknown} data
 * @returns {string[]} human-readable invariant violations; empty means valid.
 */
export function checkInvariants(data) {
  const issues = [];
  if (!isRecord(data) || !isRecord(data.scenarios)) return ['/scenarios missing'];

  checkAllNumbersFinite(data, '', issues);

  const scenarios = data.scenarios;
  const initialRiskTimes = [];
  if (isRecord(scenarios.water)) checkWater(scenarios.water, issues, initialRiskTimes);
  if (isRecord(scenarios.medication)) checkMedication(scenarios.medication, issues, initialRiskTimes);
  if (isRecord(scenarios.co)) checkIntegration('co', scenarios.co, issues, initialRiskTimes);
  if (isRecord(scenarios.oil)) checkIntegration('oil', scenarios.oil, issues, initialRiskTimes);

  if (initialRiskTimes.length > 1) {
    issues.push(`at most one risk entry may occur at time 0 (found ${initialRiskTimes.length})`);
  }

  return [...new Set(issues)];
}
