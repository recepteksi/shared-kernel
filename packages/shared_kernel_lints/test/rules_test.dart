import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:shared_kernel_lints/src/rules/failure_codes_in_one_place.dart';
import 'package:shared_kernel_lints/src/rules/no_local_kernel_type.dart';
import 'package:shared_kernel_lints/src/rules/use_kernel_chars.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

// The names of the tests are how test_reflective_loader finds them.
// ignore_for_file: non_constant_identifier_names

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UseKernelCharsTest);
    defineReflectiveTests(NoLocalKernelTypeTest);
    defineReflectiveTests(FailureCodesInOnePlaceTest);
  });
}

@reflectiveTest
class UseKernelCharsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = UseKernelChars();
    super.setUp();
  }

  Future<void> test_emptyText() => assertDiagnostics("final a = '';", [lint(10, 2)]);

  Future<void> test_separator() => assertDiagnostics("final a = 'x' + ', ';", [lint(16, 4)]);

  Future<void> test_words() => assertNoDiagnostics("final a = 'Recipe';");

  Future<void> test_insideASentence() => assertNoDiagnostics(r"String say(int a) => '$a, $a';");

  Future<void> test_piecesOfALongText() => assertNoDiagnostics("final a = 'one' ' ' 'two';");
}

@reflectiveTest
class NoLocalKernelTypeTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoLocalKernelType();
    super.setUp();
  }

  Future<void> test_sameName() => assertDiagnostics('class Failure {}', [lint(6, 7)]);

  Future<void> test_oldName() => assertDiagnostics('abstract class BaseEntity {}', [lint(15, 10)]);

  Future<void> test_enum() => assertDiagnostics('enum FailureKind { a }', [lint(5, 11)]);

  Future<void> test_ownName() => assertNoDiagnostics('class RecipeRepository {}');
}

@reflectiveTest
class FailureCodesInOnePlaceTest extends AnalysisRuleTest {
  static const String _type = 'class FailureCode { const FailureCode(String value); }\n';

  @override
  void setUp() {
    rule = FailureCodesInOnePlace();
    super.setUp();
  }

  Future<void> test_elsewhere() => assertDiagnostics("${_type}const a = FailureCode('wrong_pin');", [
    lint(_type.length + 10, 24, name: 'failure_codes_in_one_place'),
  ]);

  Future<void> test_alreadyShared() => assertDiagnostics("${_type}const a = FailureCode('not_found');", [
    lint(_type.length + 22, 11, name: 'failure_code_is_shared'),
  ]);

  Future<void> test_inTheOneFile() async {
    final file = newFile('$testPackageLibPath/app_failure_codes.dart', "${_type}const a = FailureCode('wrong_pin');");
    await assertNoDiagnosticsInFile(file.path);
  }
}
