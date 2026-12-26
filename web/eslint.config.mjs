import tsParser from '@typescript-eslint/parser';
import { noBrandAssertion, noContractMath, noRiskRecompute } from './eslint-rules/contract-rules.mjs';

export default [
  {
    ignores: ['dist/**', 'node_modules/**', 'src/contract/*.generated.ts'],
  },
  {
    files: ['src/**/*.{ts,tsx}'],
    languageOptions: {
      parser: tsParser,
      parserOptions: {
        project: './tsconfig.json',
        tsconfigRootDir: import.meta.dirname,
        ecmaVersion: 'latest',
        sourceType: 'module',
      },
    },
    plugins: {
      gharsafe: {
        rules: {
          'no-contract-math': noContractMath,
          'no-risk-recompute': noRiskRecompute,
          'no-brand-assertion': noBrandAssertion,
        },
      },
    },
    rules: {
      'gharsafe/no-contract-math': 'error',
      'gharsafe/no-risk-recompute': 'error',
      'gharsafe/no-brand-assertion': 'error',
    },
  },
];
