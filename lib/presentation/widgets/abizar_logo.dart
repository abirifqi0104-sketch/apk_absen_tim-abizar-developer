import 'package:material_ui/material_ui.dart';

/// Official ABIZAR DEV studio emblem rendered from project assets.
class AbizarLogo extends StatelessWidget {
  final double size;

  const AbizarLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/abizar_logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
