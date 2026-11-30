import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// La bienvenida y el ingreso se ven siempre claros. El modo oscuro es solo
/// para dentro de la cuenta, como comprador o productor.
class SiempreClaro extends StatelessWidget {
  const SiempreClaro({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Theme(data: AppTheme.claro, child: child);
}
