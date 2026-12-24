import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../l10n/traductor.dart';
import 'mapa_ruta.dart';

/// Mapa de OpenStreetMap con la ruta por las calles, de la finca al destino. Se
/// puede mover, acercar y volver a centrar. Los dos puntos son SIMULADOS: la
/// app todavía no guarda coordenadas. Sin internet se muestra el mapa dibujado.
class MapaReal extends StatefulWidget {
  const MapaReal({
    super.key,
    required this.distancia,
    required this.minutos,
    required this.puntos,
    this.alto = 190,
  });

  /// El camino, de la finca (primero) al destino (último).
  final List<LatLng> puntos;

  final String distancia;
  final int minutos;
  final double alto;

  /// Las pruebas lo apagan: no deben descargar nada de internet.
  static bool conInternet = true;

  @override
  State<MapaReal> createState() => _MapaRealState();
}

class _MapaRealState extends State<MapaReal> {
  bool _sinMapa = false;
  int _fallos = 0;
  final _mapa = MapController();

  /// Encuadre que deja toda la ruta a la vista.
  CameraFit get _encuadre => CameraFit.coordinates(
    coordinates: widget.puntos,
    padding: const EdgeInsets.all(48),
  );

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

  void _acercar(double cuanto) {
    final camara = _mapa.camera;
    _mapa.move(camara.center, (camara.zoom + cuanto).clamp(11, 18));
  }

  @override
  Widget build(BuildContext context) {
    if (!MapaReal.conInternet || _sinMapa) {
      return MapaRuta(
        distancia: widget.distancia,
        minutos: widget.minutos,
        alto: widget.alto,
      );
    }
    final colores = Theme.of(context).colorScheme;
    Marker marca(LatLng punto, IconData icono, Color color) => Marker(
      point: punto,
      width: 40,
      height: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(icono, color: Colors.white, size: 22),
      ),
    );
    Widget etiqueta(String texto) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colores.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: colores.onSurface,
        ),
      ),
    );
    return Semantics(
      label: 'Mapa de la ruta, a {0}, unos {1} minutos'.trCon([
        widget.distancia,
        widget.minutos,
      ]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: widget.alto,
          child: Stack(
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: FlutterMap(
                  mapController: _mapa,
                  options: MapOptions(
                    initialCameraFit: _encuadre,
                    minZoom: 11,
                    maxZoom: 18,
                    // Todo menos girar el mapa.
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'ec.edu.uide.surca',
                      errorTileCallback: (_, _, _) {
                        // Un cuadro que falla no quita el mapa; muchos sí.
                        if (++_fallos >= 8 && mounted && !_sinMapa) {
                          setState(() => _sinMapa = true);
                        }
                      },
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: widget.puntos,
                          color: const Color(0xFF1F4D2E),
                          strokeWidth: 5,
                          borderColor: Colors.white,
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        marca(
                          widget.puntos.first,
                          Icons.agriculture_rounded,
                          const Color(0xFF1F4D2E),
                        ),
                        marca(
                          widget.puntos.last,
                          Icons.location_on_rounded,
                          const Color(0xFFB3261E),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 10,
                bottom: 26,
                child: Column(
                  children: [
                    for (final (icono, ayuda, alPulsar) in [
                      (Icons.add_rounded, 'Acercar'.tr, () => _acercar(1)),
                      (Icons.remove_rounded, 'Alejar'.tr, () => _acercar(-1)),
                      (
                        Icons.center_focus_strong_rounded,
                        'Ver toda la ruta'.tr,
                        () {
                          _mapa.fitCamera(_encuadre);
                        },
                      ),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: IconButton(
                          tooltip: ayuda,
                          onPressed: alPulsar,
                          icon: Icon(icono, size: 20),
                          // Blancos y chicos, para que no tapen el mapa.
                          style: IconButton.styleFrom(
                            backgroundColor: colores.surface,
                            foregroundColor: colores.primary,
                            side: BorderSide(color: colores.outlineVariant),
                            fixedSize: const Size(36, 36),
                            minimumSize: const Size(36, 36),
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // El crédito es obligatorio para usar estos mapas.
              Positioned(
                right: 6,
                bottom: 4,
                child: ColoredBox(
                  color: colores.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '© OpenStreetMap',
                      style: TextStyle(fontSize: 11, color: colores.onSurface),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: etiqueta(
                  'A {0} ({1} min)'.trCon([widget.distancia, widget.minutos]),
                ),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: etiqueta('Puntos simulados'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
