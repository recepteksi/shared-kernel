import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:shared_kernel_lints/src/kernel_names.dart';

/// Refuses a second declaration of something the kernel already has.
class NoLocalKernelType extends AnalysisRule {
  /// Creates the rule.
  NoLocalKernelType() : super(name: code.lowerCaseName, description: 'Refuse a second copy of a kernel type.');

  /// What it reports.
  static const LintCode code = LintCode(
    'no_local_kernel_type',
    "'{0}' is '{1}' in shared_kernel.",
    correctionMessage: 'Import it. If it lacks something, add that to shared_kernel.',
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
    for (final declaration in node.declarations) {
      final element = declaration.declaredFragment;
      final found = element?.name;
      final offset = element?.nameOffset;
      final name = kernelTypeNames[found];
      if (found == null || offset == null || name == null) continue;
      _rule.reportAtOffset(offset, found.length, arguments: [found, name]);
    }
  }
}
