import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../l10n/textos.dart';
import '../../models/producto.dart';
import '../catalogo/campo_busqueda.dart';
import '../icono_alimento.dart';
import 'comunes.dart';

/// Categorías en computadora: título al centro, buscador y una tarjeta por
/// categoría con cuántos productos tiene.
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

  Widget _tarjeta(BuildContext context, Categoria c, int? cantidad) {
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
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              IconoAlimento(
                iconoCategoria(c),
                color: colores.primary,
                tamano: 48,
              ),
              const SizedBox(height: 8),
              Text(
                textos.categoria(c),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.titleMedium!.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colores.onSurface,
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
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  textos.descripcionCategoria(c.name),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodySmall!.copyWith(
                    fontSize: 13,
                    color: colores.onSurface,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    textos.explorar,
                    style: tema.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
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
