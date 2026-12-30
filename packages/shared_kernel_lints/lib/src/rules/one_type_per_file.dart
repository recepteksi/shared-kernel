import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Wants each public type in a file of its own, so a type is found by its file's name.
///
/// A sealed type and its cases may share one, because the language keeps them in one library. Private types do not count.
class OneTypePerFile extends AnalysisRule {
  /// Creates the rule.
  OneTypePerFile() : super(name: code.lowerCaseName, description: 'Keep one public type in a file.');

  /// What it reports.
  static const LintCode code = LintCode(
    'one_type_per_file',
    "'{0}' shares a file with '{1}'.",
    correctionMessage: 'Move it to a file of its own.',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInLibDir) registry.addCompilationUnit(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule);

  final AnalysisRule _rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final types = [
      for (final declaration in node.declarations)
        if (_isType(declaration) && _isPublic(declaration)) declaration,
    ];
    if (types.length < 2) return;
    final first = types.first;
    final firstName = first.declaredFragment?.name ?? '';
    final isSealed = first is ClassDeclaration && first.sealedKeyword != null;
    for (final type in types.skip(1)) {
      final name = type.declaredFragment?.name;
      final offset = type.declaredFragment?.nameOffset;
      if (name == null || offset == null || (isSealed && _isCaseOf(firstName, type))) continue;
      _rule.reportAtOffset(offset, name.length, arguments: [name, firstName]);
    }
  }

  static bool _isType(CompilationUnitMember member) => switch (member) {
    ClassDeclaration() ||
    MixinDeclaration() ||
    EnumDeclaration() ||
    ExtensionDeclaration() ||
    ExtensionTypeDeclaration() ||
    TypeAlias() => true,
    _ => false,
  };

  static bool _isPublic(CompilationUnitMember member) {
    final name = member.declaredFragment?.name;
    return name != null && !name.startsWith('_');
  }

  static bool _isCaseOf(String sealed, CompilationUnitMember member) =>
      member is ClassDeclaration &&
      [
        ?member.extendsClause?.superclass,
        ...?member.implementsClause?.interfaces,
      ].any((type) => type.name.lexeme == sealed);
}
