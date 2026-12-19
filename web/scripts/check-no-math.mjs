import { ESLint } from 'eslint';
import { resolve, dirname, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import allowlist from './no-math-allowlist.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');

const eslint = new ESLint({
  cwd: root,
  errorOnUnmatchedPattern: false,
});

const results = await eslint.lintFiles(['src']);
const isAllowed = (filePath, message) => {
  const rel = relative(root, filePath).replace(/\\/g, '/');
  return allowlist.some(
    (entry) =>
      entry.file.replace(/\\/g, '/') === rel &&
      entry.line === message.line &&
      entry.ruleId === message.ruleId &&
      typeof entry.reason === 'string' &&
      entry.reason.trim().length > 0,
  );
};

const violations = [];
for (const result of results) {
  for (const message of result.messages) {
    if (message.severity !== 2) continue;
    if (isAllowed(result.filePath, message)) continue;
    violations.push({ file: result.filePath, ...message });
  }
}

if (violations.length > 0) {
  console.error('Contract math check failed:');
  for (const v of violations) {
    console.error(` - ${relative(root, v.file).replace(/\\/g, '/')}:${v.line}:${v.column} ${v.ruleId}: ${v.message}`);
  }
  process.exit(1);
}

console.log('Contract math check passed: no arithmetic, Math.* or aggregation on branded contract numbers.');
