// Match the default output selected by GharSafe.m in the synced V2 project.
// Never fall back to an old checkout or the bundled sample snapshot.
import { existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { resolve, join } from 'node:path';

export function findMatlabSource(env = process.env, home = homedir()) {
  if (env.GHARSAFE_RESULTS_PATH) return resolve(env.GHARSAFE_RESULTS_PATH);
  const roots = env.GHARSAFE_MATLAB_DRIVE
    ? [env.GHARSAFE_MATLAB_DRIVE]
    : [join(home, 'MATLAB Drive'), join(home, 'Documents', 'MATLAB Drive')];
  const project = roots.map(root => resolve(root, 'GharSafeV2'))
    .find(root => existsSync(join(root, 'matlab', 'GharSafe.m')));
  const base = project || resolve(roots[0], 'GharSafeV2');
  const webData = join(base, 'web', 'public', 'data');
  return existsSync(webData)
    ? join(webData, 'results.json')
    : join(base, 'matlab', 'results.json');
}
