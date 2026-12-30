import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:shared_kernel_lints/src/rules/failure_codes_in_one_place.dart';
import 'package:shared_kernel_lints/src/rules/no_local_kernel_type.dart';
import 'package:shared_kernel_lints/src/rules/use_kernel_chars.dart';

/// Rules that keep an app on `shared_kernel`. All are on as soon as the plugin is listed.
class SharedKernelPlugin extends Plugin {
  @override
  String get name => 'shared_kernel_lints';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerWarningRule(UseKernelChars())
      ..registerWarningRule(NoLocalKernelType())
      ..registerWarningRule(FailureCodesInOnePlace());
  }
}
