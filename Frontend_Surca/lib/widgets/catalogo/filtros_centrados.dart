import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../../tema/tema_app.dart';
import '../icono_alimento.dart';

/// Cuántas categorías quedan a la vista; las demás van en el botón "Más".
const _aLaVista = 5;

/// Filtros de computadora: píldoras centradas y un botón "Más" que despliega
/// el resto de categorías y se vuelve a cerrar.
class FiltrosCentrados extends StatelessWidget {
  const FiltrosCentrados({
    super.key,
    required this.categorias,
    required this.filtro,
  });

  /// Todas las categorías, primero las que tienen productos.
  final List<Categoria> categorias;
  final FiltroCatalogo filtro;

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final soloFavoritos = filtro.soloFavoritos;
    final elegida = soloFavoritos ? null : filtro.categoria;
    final visibles = categorias.take(_aLaVista).toList();
    // Si se elige una de las escondidas, sale a la vista para saber cuál es.
    if (elegida != null && !visibles.contains(elegida)) visibles.add(elegida);
    final resto = [
      for (final c in categorias)
        if (!visibles.contains(c)) c,
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        _Pildora(
          texto: textos.filtroTodos,
          icono: Icons.grid_view_rounded,
          elegida:
              !soloFavoritos && elegida == null && filtro.productor == null,
          alPulsar: filtro.verTodo,
        ),
        if (soloFavoritos)
          _Pildora(
            texto: textos.filtroFavoritos,
            icono: Icons.favorite_rounded,
            elegida: true,
            alPulsar: () {},
          ),
        for (final c in visibles)
          _Pildora(
            texto: textos.categoria(c),
            alimento: iconoCategoria(c),
            elegida: elegida == c,
            alPulsar: () => filtro.elegirCategoria(c),
          ),
        if (resto.isNotEmpty) _BotonMas(categorias: resto, filtro: filtro),
      ],
    );
  }
}

class _BotonMas extends StatelessWidget {
  const _BotonMas({required this.categorias, required this.filtro});

  final List<Categoria> categorias;
  final FiltroCatalogo filtro;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final textos = context.textos;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 8),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          colores.brightness == Brightness.light
              ? ColoresMarca.blanco
              : colores.surfaceContainerLow,
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colores.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: Text(
            textos.masCategorias,
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
        ),
        for (final c in categorias)
          MenuItemButton(
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(260, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            leadingIcon: _Circulo(alimento: iconoCategoria(c)),
            onPressed: () => filtro.elegirCategoria(c),
            child: Text(
              textos.categoria(c),
              style: TextStyle(fontSize: 16, color: colores.onSurface),
            ),
          ),
      ],
      builder: (context, menu, _) => _Pildora(
        texto: textos.filtroMas,
        icono: menu.isOpen
            ? Icons.expand_less_rounded
            : Icons.more_horiz_rounded,
        elegida: false,
        alPulsar: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}

/// Dibujo o ícono dentro de un círculo suave.
class _Circulo extends StatelessWidget {
  const _Circulo({this.alimento, this.icono, this.elegido = false});

  final Alimento? alimento;
  final IconData? icono;
  final bool elegido;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final color = elegido ? colores.primary : colores.secondary;
    final dibujo = alimento;
    return Container(
      width: 34,
      height: 34,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: elegido
            ? colores.onPrimary
            : colores.primaryContainer.withValues(alpha: 0.55),
      ),
      child: FittedBox(
        child: dibujo == null
            ? Icon(icono, color: color)
            : IconoAlimento(dibujo, color: color),
      ),
    );
  }
}

class _Pildora extends StatelessWidget {
  const _Pildora({
    required this.texto,
    required this.elegida,
    required this.alPulsar,
    this.alimento,
    this.icono,
  });

  final String texto;
  final bool elegida;
  final VoidCallback alPulsar;
  final Alimento? alimento;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida
            ? colores.primary
            : colores.brightness == Brightness.light
            ? ColoresMarca.blanco
            : colores.surfaceContainerLow,
        elevation: 2,
        shadowColor: ColoresMarca.sombraSuave,
        shape: StadiumBorder(
          side: BorderSide(
            color: elegida ? colores.primary : colores.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: alPulsar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 22, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Circulo(alimento: alimento, icono: icono, elegido: elegida),
                const SizedBox(width: 10),
                Text(
                  texto,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: elegida ? colores.onPrimary : colores.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
