/// Analyzer rules that keep an app on `shared_kernel`.
///
/// An app lists this package under `plugins:` in its `analysis_options.yaml` and imports nothing.
library;

export 'src/shared_kernel_plugin.dart' show SharedKernelPlugin;
