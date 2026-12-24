import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../l10n/textos.dart';
import '../../l10n/traductor.dart';
import '../../models/producto.dart';
import '../catalogo/campo_busqueda.dart';
import '../catalogo/riel_catalogo.dart';
import 'comunes.dart';
import 'icono_categoria_linea.dart';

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

  /// En el teléfono se ven pocas categorías hasta pedir más.
  static const _primeras = 4;
  bool _todas = false;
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
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 16),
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
                      width: 290,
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
                    maxCrossAxisExtent: 235,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    mainAxisExtent:
                        126 + MediaQuery.textScalerOf(context).scale(60),
                  ),
                  delegate: SliverChildListDelegate([
                    for (final c in categorias)
                      _tarjetaAmplia(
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
    final encabezado = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A la izquierda; el margen derecho deja pasar el sol en su curva.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 130, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                textos.exploraCategorias,
                style: tema.headlineSmall!.copyWith(
                  fontFamily: 'NotoSerif',
                  fontSize: 23,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                textos.exploraSubtitulo,
                style: tema.bodySmall!.copyWith(
                  fontSize: 12.5,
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
    // Al buscar se ven todas las que coinciden.
    final recortar = _busqueda.text.trim().isEmpty;
    final visibles = recortar && !_todas
        ? categorias.take(_primeras).toList()
        : categorias;
    // Con el teléfono acostado el encabezado se desplaza con las tarjetas.
    final fijo = MediaQuery.sizeOf(context).height >= 600;
    final lista = ListView(
      padding: EdgeInsets.zero,
      children: [
        if (!fijo) encabezado,
        for (var i = 0; i < visibles.length; i += columnas)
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
                      child: j < visibles.length
                          ? _tarjetaAmplia(
                              context,
                              visibles[j],
                              productos
                                  ?.where((p) => p.categoria == visibles[j])
                                  .length,
                              chica: true,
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
          child: categorias.isEmpty
              ? Text(
                  textos.sinResultados,
                  textAlign: TextAlign.center,
                  style: tema.bodyMedium!.copyWith(color: colores.secondary),
                )
              : recortar && categorias.length > _primeras
              ? OutlinedButton.icon(
                  key: const Key('mas_categorias'),
                  onPressed: () => setState(() => _todas = !_todas),
                  icon: Icon(
                    _todas
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: doradoCategorias,
                  ),
                  label: Text(_todas ? 'Mostrar menos'.tr : 'Mostrar más'.tr),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colores.primary,
                    backgroundColor: fondoCaja(context),
                    side: const BorderSide(color: doradoCategorias, width: 1.2),
                    minimumSize: const Size.fromHeight(46),
                    textStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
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

  /// Cantidad arriba a la derecha, ícono de línea y borde dorado. Es la misma
  /// en la computadora y en el teléfono, donde la letra es más chica.
  Widget _tarjetaAmplia(
    BuildContext context,
    Categoria c,
    int? cantidad, {
    bool chica = false,
  }) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    const radio = BorderRadius.all(Radius.circular(14));
    return Material(
      color: fondoCaja(context),
      shape: const RoundedRectangleBorder(
        borderRadius: radio,
        side: BorderSide(color: doradoCategorias, width: 1.2),
      ),
      child: InkWell(
        borderRadius: radio,
        onTap: () => widget.alElegir(c),
        child: Padding(
          padding: chica
              ? const EdgeInsets.all(8)
              : const EdgeInsets.fromLTRB(10, 10, 10, 8),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: doradoCategorias.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    cantidad == null ? '…' : textos.numeroProductos(cantidad),
                    style: tema.labelSmall!.copyWith(color: colores.onSurface),
                  ),
                ),
              ),
              SizedBox(height: chica ? 0 : 4),
              IconoCategoriaLinea(
                c,
                color: colores.primary,
                tamano: chica ? 34 : 42,
              ),
              SizedBox(height: chica ? 4 : 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  textos.categoria(c),
                  maxLines: 1,
                  style: tema.titleMedium!.copyWith(
                    fontSize: chica ? 15 : null,
                    fontFamily: 'NotoSerif',
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
              SizedBox(height: chica ? 3 : 6),
              Expanded(
                child: Text(
                  textos.descripcionCategoria(c.name),
                  textAlign: TextAlign.center,
                  // En el teléfono la tarjeta crece lo que pida el texto.
                  maxLines: chica ? 5 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodySmall!.copyWith(
                    fontSize: chica ? 11.5 : null,
                    height: chica ? 1.35 : null,
                    color: colores.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
