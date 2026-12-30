import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Refuses a file of more than [maxLines] lines of code: by then it does more than one thing.
///
/// Comments and empty lines do not count, so nobody saves on either.
class ShortFile extends AnalysisRule {
  /// Creates the rule.
  ShortFile() : super(name: code.lowerCaseName, description: 'Keep a file under $maxLines lines of code.');

  /// The most lines of code a file may have.
  static const int maxLines = 300;

  /// What it reports.
  static const LintCode code = LintCode(
    'short_file',
    'This file has {0} lines of code, more than $maxLines.',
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
    final code = <int>{};
    // Comments hang on the token after them, so walking the tokens passes them by.
    for (Token? token = node.beginToken; token != null && !token.isEof; token = token.next) {
      final last = node.lineInfo.getLocation(token.end).lineNumber;
      for (var line = node.lineInfo.getLocation(token.offset).lineNumber; line <= last; line++) {
        code.add(line);
      }
    }
    if (code.length > ShortFile.maxLines) _rule.reportAtToken(node.beginToken, arguments: [code.length]);
  }
}
