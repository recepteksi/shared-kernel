import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:shared_kernel_lints/src/kernel_names.dart';

/// Keeps an app's own failure codes in one file, and refuses one the kernel already has.
class FailureCodesInOnePlace extends MultiAnalysisRule {
  /// Creates the rule.
  FailureCodesInOnePlace()
    : super(name: 'failure_codes_in_one_place', description: "Keep an app's failure codes in one file.");

  /// A code the kernel has.
  static const LintCode shared = LintCode(
    'failure_code_is_shared',
    "'{0}' is 'FailureCodes.{1}' in shared_kernel.",
    correctionMessage: "Try using 'FailureCodes.{1}'.",
    severity: DiagnosticSeverity.WARNING,
  );

  /// A code declared outside the one file.
  static const LintCode elsewhere = LintCode(
    'failure_codes_in_one_place',
    'Failure codes are declared in one file, whose name ends in failure_codes.dart.',
    correctionMessage: 'Move it there. If another app could use it, add it to shared_kernel.',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  List<LintCode> get diagnosticCodes => const [shared, elsewhere];

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInLibDir) registry.addInstanceCreationExpression(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule, this._context);

  final MultiAnalysisRule _rule;
  final RuleContext _context;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme != 'FailureCode') return;
    final first = node.argumentList.arguments.firstOrNull;
    final value = first is SimpleStringLiteral ? first.value : null;
    final name = failureCodeNames[value];
    if (first != null && value != null && name != null) {
      _rule.reportAtNode(first, arguments: [value, name], diagnosticCode: FailureCodesInOnePlace.shared);
      return;
    }
    final path = _context.currentUnit?.file.shortName ?? '';
    if (!path.endsWith('failure_codes.dart')) {
      _rule.reportAtNode(node, diagnosticCode: FailureCodesInOnePlace.elsewhere);
    }
  }
}
