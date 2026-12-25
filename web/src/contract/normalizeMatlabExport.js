// MATLAB jsonencode represents an absent crossing direction as [] in some
// custom runs. Map only that empty sentinel to the contract's null.
export function normalizeMatlabExport(raw) {
  const scenarios = raw?.scenarios;
  if (!scenarios || typeof scenarios !== 'object') return raw;
  const runs = [
    scenarios.water?.submodels?.volume, scenarios.water?.submodels?.chlorine,
    scenarios.medication?.runs?.normal, scenarios.medication?.runs?.extraDose,
    scenarios.co, scenarios.oil,
  ];
  for (const run of runs) {
    const future = run?.threshold?.future;
    if (future?.source === 'none' && future.status !== 'found' &&
        Array.isArray(future.crossingDir) && future.crossingDir.length === 0) {
      future.crossingDir = null;
    }
  }
  return raw;
}
