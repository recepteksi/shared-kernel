import 'package:material_ui/material_ui.dart';
import 'package:shared_kernel_flutter/shared_kernel_flutter.dart';

const _palette = BrandPalette(
  background: Color(0xFFEBEFF1),
  surface: Color(0xFFFFFFFF),
  ink: Color(0xFF12181D),
  inkMuted: Color(0xFF52606A),
  line: Color(0xFFDCE2E6),
  accent: Color(0xFFFF7A1A),
  onAccent: Color(0xFF12181D),
  danger: Color(0xFFB91C1C),
  onDanger: Color(0xFFFFFFFF),
  warning: Color(0xFF8A5200),
  onWarning: Color(0xFFFFFFFF),
  success: Color(0xFF1F6F54),
  onSuccess: Color(0xFFFFFFFF),
);

void main() => runApp(MaterialApp(theme: kernelTheme(_palette), home: const _Home()));

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Container(
        padding: const EdgeInsets.all(Spacing.s24),
        decoration: BoxDecoration(color: context.palette.accent, borderRadius: BorderRadius.circular(Radii.r16)),
        child: Text(
          'One palette',
          style: TextStyle(color: context.palette.onAccent, fontSize: TextSizes.t20),
        ),
      ),
    ),
  );
}
