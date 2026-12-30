import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:shared_kernel_lints/src/rules/catch_only_in_guard.dart';
import 'package:shared_kernel_lints/src/rules/failure_codes_in_one_place.dart';
import 'package:shared_kernel_lints/src/rules/no_local_kernel_type.dart';
import 'package:shared_kernel_lints/src/rules/one_type_per_file.dart';
import 'package:shared_kernel_lints/src/rules/short_file.dart';
import 'package:shared_kernel_lints/src/rules/use_kernel_chars.dart';

/// Rules that keep an app on `shared_kernel`, on as soon as the plugin is listed, and rules about how its code is
/// written, which an app switches on under `diagnostics:`.
class SharedKernelPlugin extends Plugin {
  @override
  String get name => 'shared_kernel_lints';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerWarningRule(UseKernelChars())
      ..registerWarningRule(NoLocalKernelType())
      ..registerWarningRule(FailureCodesInOnePlace())
      ..registerLintRule(OneTypePerFile())
      ..registerLintRule(CatchOnlyInGuard())
      ..registerLintRule(ShortFile());
  }
}
