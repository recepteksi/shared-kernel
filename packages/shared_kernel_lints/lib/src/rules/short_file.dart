import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Refuses a file of more than [maxLines] lines: by then it does more than one thing.
class ShortFile extends AnalysisRule {
  /// Creates the rule.
  ShortFile() : super(name: code.lowerCaseName, description: 'Keep a file under $maxLines lines.');

  /// The most lines a file may have.
  static const int maxLines = 300;

  /// What it reports.
  static const LintCode code = LintCode(
    'short_file',
    'This file has {0} lines, more than $maxLines.',
    correctionMessage: 'Move a part of it that stands on its own to another file.',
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
    final end = node.lineInfo.getLocation(node.endToken.offset);
    // After a closing line break the end stands on a line that has nothing on it.
    final lines = end.columnNumber == 1 ? end.lineNumber - 1 : end.lineNumber;
    if (lines > ShortFile.maxLines) _rule.reportAtToken(node.beginToken, arguments: [lines]);
  }
}
