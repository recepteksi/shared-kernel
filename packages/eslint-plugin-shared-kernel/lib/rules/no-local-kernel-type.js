import { kernelTypeNames } from '../kernel-names.js';

const DOCS = 'https://github.com/recepteksi/shared-kernel/tree/main/packages/eslint-plugin-shared-kernel#no-local-kernel-type';

export const noLocalKernelType = {
  meta: {
    type: 'problem',
    docs: { description: 'Refuse a second declaration of something shared-kernel already has.', url: DOCS },
    messages: { alreadyThere: '`{{found}}` is `{{name}}` in @shared-kernel/core. Import it; if it lacks something, add that there.' },
    schema: [],
  },
  create(context) {
    const check = (id) => {
      const name = id?.type === 'Identifier' ? kernelTypeNames.get(id.name) : undefined;
      if (name !== undefined) context.report({ node: id, messageId: 'alreadyThere', data: { found: id.name, name } });
    };
    /** Only a module's own declarations: a local variable called `result` or a parameter is nobody's copy. */
    const isTopLevel = (node) => node.parent.type === 'Program' || node.parent.type === 'ExportNamedDeclaration' || node.parent.type === 'ExportDefaultDeclaration';
    const checkDeclaration = (node) => {
      if (isTopLevel(node)) check(node.id);
    };
    return {
      ClassDeclaration: checkDeclaration,
      FunctionDeclaration: checkDeclaration,
      TSInterfaceDeclaration: checkDeclaration,
      TSTypeAliasDeclaration: checkDeclaration,
      TSEnumDeclaration: checkDeclaration,
      VariableDeclaration(node) {
        if (isTopLevel(node)) node.declarations.forEach((declaration) => check(declaration.id));
      },
    };
  },
};
