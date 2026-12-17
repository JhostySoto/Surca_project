import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../models/producto.dart';
import 'amplio/categorias_amplias.dart';

/// La sección de categorías. El diseño es el mismo en teléfono y computadora;
/// al elegir una se ve en el catálogo.
class PestanaCategorias extends StatelessWidget {
  const PestanaCategorias({
    super.key,
    required this.api,
    required this.alElegir,
  });

  /// Para contar los productos de cada categoría.
  final ApiSimulada api;

  final ValueChanged<Categoria> alElegir;

  @override
  Widget build(BuildContext context) =>
      CategoriasAmplias(api: api, alElegir: alElegir);
}

/// Título grande de cada sección.
class TituloPestana extends StatelessWidget {
  const TituloPestana(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: Theme.of(context).textTheme.headlineLarge!.copyWith(
      fontSize: 38,
      height: 1.1,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.secondary,
    ),
  );
}
