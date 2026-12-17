import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../l10n/textos.dart';
import '../../models/producto.dart';
import '../catalogo/campo_busqueda.dart';
import '../catalogo/riel_catalogo.dart';
import '../icono_alimento.dart';
import 'comunes.dart';

/// Categorías: título, buscador y una tarjeta por categoría con cuántos
/// productos tiene. En teléfono van dos tarjetas por fila.
class CategoriasAmplias extends StatefulWidget {
  const CategoriasAmplias({
    super.key,
    required this.api,
    required this.alElegir,
  });

  final ApiSimulada api;
  final ValueChanged<Categoria> alElegir;

  @override
  State<CategoriasAmplias> createState() => _CategoriasAmpliasState();
}

class _CategoriasAmpliasState extends State<CategoriasAmplias> {
  final _busqueda = TextEditingController();
  late final Future<List<Producto>> _productos = widget.api.obtenerProductos();

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return FutureBuilder<List<Producto>>(
      future: _productos,
      builder: (context, datos) => ListenableBuilder(
        listenable: _busqueda,
        builder: (context, _) {
          final buscado = _busqueda.text.trim().toLowerCase();
          final categorias = [
            for (final c in Categoria.ofrecidas)
              if ('${textos.categoria(c)} ${textos.descripcionCategoria(c.name)}'
                  .toLowerCase()
                  .contains(buscado))
                c,
          ];
          if (!RielCatalogo.deComputadora(context)) {
            return _telefono(context, categorias, datos.data);
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(32, 36, 32, 24),
                sliver: SliverToBoxAdapter(
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      const Positioned(left: 0, top: 0, child: FlechaVolver()),
                      Column(
                        children: [
                          Text(
                            textos.exploraCategorias,
                            textAlign: TextAlign.center,
                            style: tema.headlineLarge!.copyWith(
                              fontFamily: 'NotoSerif',
                              fontWeight: FontWeight.w700,
                              color: colores.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            textos.exploraSubtitulo,
                            textAlign: TextAlign.center,
                            style: tema.bodyLarge!.copyWith(
                              color: colores.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 18),
                sliver: SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 340,
                      child: CampoBusqueda(
                        controlador: _busqueda,
                        sugerencia: textos.buscarCategorias,
                        margen: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    mainAxisExtent:
                        190 + MediaQuery.textScalerOf(context).scale(60),
                  ),
                  delegate: SliverChildListDelegate([
                    for (final c in categorias)
                      _tarjeta(
                        context,
                        c,
                        datos.data?.where((p) => p.categoria == c).length,
                      ),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    categorias.isEmpty
                        ? textos.sinResultados
                        : textos.mostrandoCategorias(categorias.length),
                    textAlign: TextAlign.center,
                    style: tema.bodyMedium!.copyWith(color: colores.secondary),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _telefono(
    BuildContext context,
    List<Categoria> categorias,
    List<Producto>? productos,
  ) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final letra = MediaQuery.textScalerOf(context);
    // Con la letra muy grande dos tarjetas por fila quedan apretadas.
    final columnas =
        MediaQuery.sizeOf(context).width < 320 || letra.scale(10) > 14 ? 1 : 2;
    // El margen derecho deja libre el sol del paisaje.
    final encabezado = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 130, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                textos.exploraCategorias,
                style: tema.headlineSmall!.copyWith(
                  fontFamily: 'NotoSerif',
                  fontSize: 26,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                textos.exploraSubtitulo,
                style: tema.bodySmall!.copyWith(
                  fontSize: 13,
                  height: 1.35,
                  color: colores.secondary,
                ),
              ),
            ],
          ),
        ),
        CampoBusqueda(
          controlador: _busqueda,
          sugerencia: textos.buscarCategorias,
          margen: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 14),
      ],
    );
    // Con el teléfono acostado el encabezado se desplaza con las tarjetas.
    final fijo = MediaQuery.sizeOf(context).height >= 600;
    final lista = ListView(
      padding: EdgeInsets.zero,
      children: [
        if (!fijo) encabezado,
        for (var i = 0; i < categorias.length; i += columnas)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            // Las tarjetas de una fila miden lo mismo.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + columnas; j++) ...[
                    if (j > i) const SizedBox(width: 12),
                    Expanded(
                      child: j < categorias.length
                          ? _tarjeta(
                              context,
                              categorias[j],
                              productos
                                  ?.where((p) => p.categoria == categorias[j])
                                  .length,
                              compacta: true,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Text(
            categorias.isEmpty
                ? textos.sinResultados
                : textos.mostrandoCategorias(categorias.length),
            textAlign: TextAlign.center,
            style: tema.bodyMedium!.copyWith(color: colores.secondary),
          ),
        ),
      ],
    );
    if (!fijo) return lista;
    return Column(
      children: [
        encabezado,
        Expanded(child: lista),
      ],
    );
  }

  Widget _tarjeta(
    BuildContext context,
    Categoria c,
    int? cantidad, {
    bool compacta = false,
  }) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return Material(
      color: fondoCaja(context),
      elevation: 2,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colores.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => widget.alElegir(c),
        child: Padding(
          padding: compacta
              ? const EdgeInsets.fromLTRB(10, 16, 10, 14)
              : const EdgeInsets.all(14),
          child: Column(
            children: [
              IconoAlimento(
                iconoCategoria(c),
                color: colores.primary,
                tamano: compacta ? 40 : 48,
              ),
              SizedBox(height: compacta ? 10 : 8),
              // En una sola línea, achicando si hace falta: así todas las
              // tarjetas dejan los mismos espacios.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  textos.categoria(c),
                  maxLines: 1,
                  style: tema.titleMedium!.copyWith(
                    fontSize: compacta ? 15.5 : 17,
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colores.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  cantidad == null ? '…' : textos.numeroProductos(cantidad),
                  style: tema.bodySmall!.copyWith(color: colores.onSurface),
                ),
              ),
              SizedBox(height: compacta ? 10 : 8),
              Expanded(
                child: Text(
                  textos.descripcionCategoria(c.name),
                  textAlign: TextAlign.center,
                  maxLines: compacta ? 5 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodySmall!.copyWith(
                    fontSize: compacta ? 12.5 : 13,
                    height: compacta ? 1.35 : null,
                    color: colores.onSurface,
                  ),
                ),
              ),
              if (compacta) const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        textos.explorar,
                        style: tema.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: colores.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
