import '../l10n/traductor.dart';

/// Libras que tiene cada unidad de peso. Atado, cubeta, litro y unidad no
/// tienen un peso fijo, así que no se convierten.
const librasPorUnidad = {'libra': 1.0, 'kilo': 2.20462, 'quintal': 100.0};

/// La unidad en singular o plural, según la cantidad.
String nombreUnidad(Object? unidad, num cantidad) => cantidad == 1
    ? '$unidad'.tr
    : switch (unidad) {
        'libra' => 'libras'.tr,
        'kilo' => 'kilos'.tr,
        'quintal' => 'quintales'.tr,
        'unidad' => 'unidades'.tr,
        'atado' => 'atados'.tr,
        'cubeta' => 'cubetas'.tr,
        'litro' => 'litros'.tr,
        _ => '$unidad',
      };

/// Las mismas libras dichas en kilos y quintales.
String otrosPesos(num libras) =>
    '${(libras / librasPorUnidad['kilo']!).round()} kg · '
    '${(libras / 100).toStringAsFixed(1).replaceAll('.', ',')} qq';
