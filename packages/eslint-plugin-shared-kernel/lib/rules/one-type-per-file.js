const DOCS = 'https://github.com/recepteksi/shared-kernel/tree/main/packages/eslint-plugin-shared-kernel#one-type-per-file';
const TYPES = new Set(['ClassDeclaration', 'TSInterfaceDeclaration', 'TSTypeAliasDeclaration', 'TSEnumDeclaration']);

export const oneTypePerFile = {
  meta: {
    type: 'suggestion',
    docs: { description: 'Keep one exported type in a file, so a type is found by its file’s name.', url: DOCS },
    messages: { shared: '`{{name}}` shares a file with `{{first}}`. Move it to a file of its own.' },
    schema: [{ type: 'object', properties: { ignore: { type: 'string' } }, additionalProperties: false }],
    defaultOptions: [{}],
  },
  create(context) {
    const { ignore } = context.options[0] ?? {};
    const isIgnored = (name) => ignore !== undefined && new RegExp(ignore, 'u').test(name);
    return {
      Program(node) {
        const types = node.body
          .filter((statement) => statement.type === 'ExportNamedDeclaration' || statement.type === 'ExportDefaultDeclaration')
          .map((statement) => statement.declaration)
          .filter((declaration) => TYPES.has(declaration?.type) && declaration.id && !isIgnored(declaration.id.name));
        const [first, ...others] = types;
        for (const { id } of others) {
          // Two declarations of one name are one thing, such as an interface that adds to a class.
          if (id.name !== first.id.name) context.report({ node: id, messageId: 'shared', data: { name: id.name, first: first.id.name } });
        }
      },
    };
  },
};
