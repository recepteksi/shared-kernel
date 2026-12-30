import { charNames } from '../kernel-names.js';

const DOCS = 'https://github.com/recepteksi/shared-kernel/tree/main/packages/eslint-plugin-shared-kernel#use-kernel-chars';

/** Places where the language itself asks for a literal, so a constant cannot stand there. */
const isGrammar = (node) => {
  const { parent } = node;
  switch (parent.type) {
    case 'ImportDeclaration':
    case 'ExportNamedDeclaration':
    case 'ExportAllDeclaration':
    case 'ImportAttribute':
    case 'ImportExpression':
    case 'TSLiteralType':
    case 'TSEnumMember':
    case 'TSExternalModuleReference':
    case 'JSXAttribute':
      return true;
    case 'ExpressionStatement':
      return parent.directive !== undefined;
    case 'Property':
    case 'PropertyDefinition':
    case 'MethodDefinition':
      return parent.key === node && !parent.computed;
    default:
      return false;
  }
};

export const useKernelChars = {
  meta: {
    type: 'suggestion',
    docs: { description: 'Use `Chars` from @shared-kernel/core instead of writing a character or separator again.', url: DOCS },
    messages: { useChars: 'Write `Chars.{{name}}` from @shared-kernel/core instead of this literal.' },
    schema: [
      {
        type: 'object',
        properties: { ignore: { type: 'array', items: { type: 'string' }, uniqueItems: true } },
        additionalProperties: false,
      },
    ],
    defaultOptions: [{ ignore: [] }],
  },
  create(context) {
    const ignored = new Set(context.options[0]?.ignore ?? []);
    const check = (node, text) => {
      const name = charNames.get(text);
      if (name !== undefined && !ignored.has(name)) context.report({ node, messageId: 'useChars', data: { name } });
    };
    return {
      Literal(node) {
        if (typeof node.value === 'string' && !isGrammar(node)) check(node, node.value);
      },
      TemplateLiteral(node) {
        if (node.expressions.length === 0 && node.parent.type !== 'TaggedTemplateExpression') check(node, node.quasis[0].value.cooked);
      },
    };
  },
};
