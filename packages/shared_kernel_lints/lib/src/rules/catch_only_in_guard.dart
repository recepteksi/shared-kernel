import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Refuses `catch`, `on` and `catchError`: the kernel's `Guard` catches, logs, and answers with a `Result`.
class CatchOnlyInGuard extends AnalysisRule {
  /// Creates the rule.
  CatchOnlyInGuard() : super(name: code.lowerCaseName, description: 'Let Guard catch errors.');

  /// What it reports.
  static const LintCode code = LintCode(
    'catch_only_in_guard',
    'An error caught here is one nobody logs or answers for.',
    correctionMessage: "Use 'guard' or 'guardOr' of shared_kernel's Guard.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (!context.isInLibDir) return;
    final visitor = _Visitor(this);
    registry
      ..addCatchClause(this, visitor)
      ..addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule);

  final AnalysisRule _rule;

  @override
  void visitCatchClause(CatchClause node) => _rule.reportAtToken(node.onKeyword ?? node.catchKeyword!);

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'catchError' && node.target != null) _rule.reportAtNode(node.methodName);
  }
}
