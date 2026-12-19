import { createHash, randomUUID } from 'node:crypto';
import { mkdir, mkdtemp, readFile, rename, rm, stat, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { dirname, resolve, join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const scriptDir = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(scriptDir, '..');
const validatorPath = resolve(scriptDir, 'check-results.mjs');
const destinationPath = resolve(webRoot, 'public', 'data', 'results.json');
const sourceArgument = process.argv[2];
const watchMode = process.argv.slice(3).includes('--watch');

if (!sourceArgument) {
  console.error('Usage: npm run sync-matlab-results -- <MATLAB Drive results.json path> [--watch]');
  process.exit(2);
}

const sourcePath = resolve(sourceArgument);
if (sourcePath === destinationPath) {
  console.error('Source and destination are the same file; refusing to sync.');
  process.exit(2);
}

const sourceDirectory = dirname(sourcePath);
let lastHash = '';
let syncQueue = Promise.resolve();

async function validateSnapshot(snapshotPath) {
  const validation = spawnSync(process.execPath, [validatorPath, snapshotPath], {
    cwd: webRoot,
    encoding: 'utf8',
  });

  if (validation.error) {
    throw validation.error;
  }
  if (validation.status !== 0) {
    const output = [validation.stdout, validation.stderr].filter(Boolean).join('\n').trim();
    throw new Error(output || `Results validation exited with status ${validation.status}.`);
  }
}

async function syncOnce() {
  const before = await stat(sourcePath);
  const contents = await readFile(sourcePath);
  const after = await stat(sourcePath);
  if (before.size !== after.size || before.mtimeMs !== after.mtimeMs) {
    throw new Error('MATLAB Drive results changed while being read; waiting for the next update.');
  }

  const hash = createHash('sha256').update(contents).digest('hex');
  if (hash === lastHash) {
    return;
  }

  const validationDirectory = await mkdtemp(join(tmpdir(), 'gharsafe-results-'));
  const snapshotPath = join(validationDirectory, 'results.json');
  try {
    await writeFile(snapshotPath, contents, { flag: 'wx' });
    await validateSnapshot(snapshotPath);
  } finally {
    await rm(validationDirectory, { recursive: true, force: true });
  }

  await mkdir(dirname(destinationPath), { recursive: true });
  const temporaryPath = join(dirname(destinationPath), `.results-${process.pid}-${randomUUID()}.tmp`);
  try {
    await writeFile(temporaryPath, contents, { flag: 'wx' });
    await rename(temporaryPath, destinationPath);
  } catch (error) {
    await rm(temporaryPath, { force: true });
    throw error;
  }

  lastHash = hash;
  const data = JSON.parse(contents.toString('utf8'));
  console.log(
    `[SYNCED] ${sourcePath} -> ${destinationPath} (${contents.length} bytes, generatedAt=${data.meta.generatedAt}, sha256=${hash})`,
  );
}

function enqueueSync(reportFailure = true) {
  const task = syncQueue.then(syncOnce);
  syncQueue = task.catch((error) => {
    if (reportFailure) {
      console.error(`[SYNC FAILED] ${error instanceof Error ? error.message : String(error)}`);
    }
  });
  return reportFailure ? syncQueue : task;
}

async function main() {
  await stat(sourceDirectory);
  await enqueueSync(false);
  if (watchMode) {
    setInterval(() => enqueueSync(), 1000);
    console.log(`[WATCHING] polling ${sourcePath} once per second; refresh after a [SYNCED] update.`);
  }
}

main().catch((error) => {
  console.error(`[SYNC FAILED] ${error instanceof Error ? error.message : String(error)}`);
  process.exitCode = 1;
});
