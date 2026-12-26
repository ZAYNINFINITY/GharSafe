// MATLAB jsonencode represents an absent crossing direction as [] in some
// custom runs. Map only that empty sentinel to the contract's null.
//
// Pure boundary adapter: unchanged inputs are returned untouched; the affected
// objects are shallow-copied along the path so the caller's value is never mutated.

const RUN_PATHS = [
  ['water', 'submodels', 'volume'],
  ['water', 'submodels', 'chlorine'],
  ['medication', 'runs', 'normal'],
  ['medication', 'runs', 'extraDose'],
  ['co'],
  ['oil'],
];

function updatePath(root, path, update) {
  if (!root || typeof root !== 'object') return root;
  const [key, ...rest] = path;
  const child = root[key];
  if (child === undefined) return root;
  const nextChild = rest.length === 0
    ? update(child)
    : updatePath(child, rest, update);
  return nextChild === child ? root : { ...root, [key]: nextChild };
}

function normalizeRun(run) {
  if (!run || typeof run !== 'object') return run;
  const { threshold } = run;
  if (!threshold || typeof threshold !== 'object') return run;
  const { future } = threshold;
  if (!future || typeof future !== 'object') return run;
  if (future.source !== 'none' || future.status === 'found') return run;
  if (!Array.isArray(future.crossingDir) || future.crossingDir.length !== 0) return run;
  return {
    ...run,
    threshold: {
      ...threshold,
      future: { ...future, crossingDir: null },
    },
  };
}

/**
 * @param {unknown} raw
 * @returns {unknown}
 */
export function normalizeMatlabExport(raw) {
  if (!raw || typeof raw !== 'object') return raw;
  const scenarios = raw.scenarios;
  if (!scenarios || typeof scenarios !== 'object') return raw;
  const nextScenarios = RUN_PATHS.reduce(
    (current, path) => updatePath(current, path, normalizeRun),
    scenarios,
  );
  return nextScenarios === scenarios ? raw : { ...raw, scenarios: nextScenarios };
}
