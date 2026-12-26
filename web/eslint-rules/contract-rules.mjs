import { ESLintUtils } from '@typescript-eslint/utils';

const MATH_METHODS = new Set([
  'log',
  'exp',
  'pow',
  'sqrt',
  'abs',
  'min',
  'max',
  'round',
  'floor',
  'ceil',
  'sign',
  'hypot',
]);

const ARITHMETIC_OPERATORS = new Set(['+', '-', '*', '/', '%', '**']);
const COMPOUND_OPERATORS = new Set(['+=', '-=', '*=', '/=', '%=', '**=']);
const COMPARISON_OPERATORS = new Set(['<', '>', '<=', '>=']);

function isGeneratedContractFile(filename) {
  return filename.replace(/\\/g, '/').includes('/src/contract/');
}

function getFileName(context) {
  return context.filename ?? context.getFilename?.() ?? '';
}

function propertyName(node) {
  if (!node) return null;
  if (node.type === 'Identifier') return node.name;
  if (node.type === 'MemberExpression' && !node.computed) return propertyName(node.property);
  return null;
}

function hasBrandProperty(type) {
  return Boolean(type && typeof type.getProperty === 'function' && type.getProperty('__contract'));
}

function isGeneratedContractType(type) {
  const symbol = type?.aliasSymbol ?? type?.getSymbol?.();
  const declarations = symbol?.getDeclarations?.() ?? [];
  return declarations.some((declaration) =>
    declaration.getSourceFile().fileName.replace(/\\/g, '/').endsWith('/src/contract/branded.generated.ts'),
  );
}

function isBrandedType(type) {
  if (!type) return false;
  if (hasBrandProperty(type)) return true;
  if (type.isUnion?.() || type.isIntersection?.()) {
    return type.types.some((part) => isBrandedType(part));
  }
  if (type.aliasSymbol?.getName?.() === 'ContractNumber') return true;
  if (isGeneratedContractType(type)) return true;
  if (type.typeArguments?.length && type.typeArguments.some((part) => isBrandedType(part))) return true;
  return false;
}

function createRule(meta, check) {
  return {
    meta,
    create(context) {
      const services = ESLintUtils.getParserServices(context, true);
      const checker = services.program.getTypeChecker();
      const getType = (node) => checker.getTypeAtLocation(services.esTreeNodeToTSNodeMap.get(node));
      return check({ context, getType });
    },
  };
}

export const noContractMath = createRule(
  {
    type: 'problem',
    docs: {
      description: 'Disallow arithmetic and aggregation on MATLAB contract numbers in presentation code.',
    },
    schema: [],
    messages: {
      arithmetic: 'Do not compute with a contract number. MATLAB is the only numerical engine.',
      mathCall: 'Do not call Math.{{name}} on a contract number. MATLAB is the only numerical engine.',
      reduce: 'Do not aggregate contract numbers in the web app. MATLAB already computed the summary.',
    },
  },
  ({ context, getType }) => {
    if (isGeneratedContractFile(getFileName(context))) return {};

    const reportIfBranded = (node, messageId, data) => {
      if (isBrandedType(getType(node))) context.report({ node, messageId, data });
    };

    return {
      BinaryExpression(node) {
        if (!ARITHMETIC_OPERATORS.has(node.operator) && !COMPOUND_OPERATORS.has(node.operator)) return;
        reportIfBranded(node.left, 'arithmetic');
        reportIfBranded(node.right, 'arithmetic');
      },
      AssignmentExpression(node) {
        if (!COMPOUND_OPERATORS.has(node.operator)) return;
        reportIfBranded(node.left, 'arithmetic');
        reportIfBranded(node.right, 'arithmetic');
      },
      UnaryExpression(node) {
        if (node.operator !== '-' && node.operator !== '+') return;
        reportIfBranded(node.argument, 'arithmetic');
      },
      UpdateExpression(node) {
        reportIfBranded(node.argument, 'arithmetic');
      },
      CallExpression(node) {
        const callee = node.callee;
        if (callee.type !== 'MemberExpression' || callee.computed) return;
        const name = propertyName(callee.property);

        if (callee.object.type === 'Identifier' && callee.object.name === 'Math' && MATH_METHODS.has(name)) {
          for (const argument of node.arguments) {
            if (isBrandedType(getType(argument))) {
              context.report({ node: argument, messageId: 'mathCall', data: { name } });
            }
          }
          return;
        }

        if (name === 'reduce') {
          const arrayType = getType(callee.object);
          const elementType = arrayType?.getNumberIndexType?.();
          if (isBrandedType(elementType)) {
            context.report({ node, messageId: 'reduce' });
          }
        }
      },
    };
  },
);

export const noRiskRecompute = createRule(
  {
    type: 'problem',
    docs: {
      description: 'Disallow recomputing risk by comparing value0-like and threshold-like contract fields.',
    },
    schema: [],
    messages: {
      recompute: 'Risk flags are exported by MATLAB. Do not compare {{left}} with {{right}} in the browser.',
    },
  },
  ({ context, getType }) => {
    if (isGeneratedContractFile(getFileName(context))) return {};
    return {
      BinaryExpression(node) {
        if (!COMPARISON_OPERATORS.has(node.operator)) return;
        const left = propertyName(node.left);
        const right = propertyName(node.right);
        const riskFields = new Set(['value0', 'threshold']);
        if (left && right && riskFields.has(left) && riskFields.has(right) && left !== right) {
          context.report({ node, messageId: 'recompute', data: { left, right } });
        }
      },
    };
  },
);

export const noBrandAssertion = createRule(
  {
    type: 'problem',
    docs: {
      description: 'Only parseResults.ts may assert a branded contract type.',
    },
    schema: [],
    messages: {
      assertion: 'Only parseResults.ts may assert a branded contract type.',
    },
  },
  ({ context, getType }) => {
    const filename = getFileName(context);
    if (filename.replace(/\\/g, '/').endsWith('/src/contract/parseResults.ts')) return {};
    const checkAssertion = (node) => {
      if (isBrandedType(getType(node.typeAnnotation))) {
        context.report({ node, messageId: 'assertion' });
      }
    };
    return {
      TSAsExpression: checkAssertion,
      TSTypeAssertion: checkAssertion,
    };
  },
);
