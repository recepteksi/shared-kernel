import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:shared_kernel_lints/src/kernel_names.dart';

/// Asks for `Chars` instead of a character or separator written again.
class UseKernelChars extends AnalysisRule {
  /// Creates the rule.
  UseKernelChars() : super(name: code.lowerCaseName, description: 'Use Chars from shared_kernel.');

  /// What it reports.
  static const LintCode code = LintCode(
    'use_kernel_chars',
    "This character is 'Chars.{0}' in shared_kernel.",
    correctionMessage: "Try writing 'Chars.{0}'.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInLibDir) registry.addSimpleStringLiteral(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule);

  final AnalysisRule _rule;

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    // An import's path is not a value, and a piece of a longer sentence is not a separator.
    if (node.parent is Directive || node.parent is Configuration || node.parent is AdjacentStrings) return;
    final name = charNames[node.value];
    if (name != null) _rule.reportAtNode(node, arguments: [name]);
  }
}
