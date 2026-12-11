/// Control de los datos del registro de repartidor. Cada función devuelve el
/// aviso para la persona, o null si el dato está bien.
library;

import '../l10n/traductor.dart';

String? controlarNombre(String? valor) {
  final partes = (valor ?? '').trim().split(RegExp(r'\s+'));
  return partes.length < 2 || partes.any((p) => p.length < 2)
      ? 'Escribe tu nombre y apellido'.tr
      : null;
}

/// Cédula ecuatoriana: provincia, tercer dígito y dígito verificador.
String? controlarCedula(String? valor) {
  final texto = (valor ?? '').trim();
  if (!RegExp(r'^\d{10}$').hasMatch(texto)) {
    return 'La cédula tiene 10 números'.tr;
  }
  final noValida = 'Esa cédula no es válida'.tr;
  final digitos = texto.split('').map(int.parse).toList();
  final provincia = digitos[0] * 10 + digitos[1];
  if (provincia != 30 && (provincia < 1 || provincia > 24)) return noValida;
  if (digitos[2] > 5) return noValida;
  var suma = 0;
  for (var i = 0; i < 9; i++) {
    final producto = digitos[i] * (i.isEven ? 2 : 1);
    suma += producto > 9 ? producto - 9 : producto;
  }
  return (10 - suma % 10) % 10 == digitos[9] ? null : noValida;
}

String? controlarCelular(String? valor) =>
    RegExp(r'^09\d{8}$').hasMatch((valor ?? '').trim())
    ? null
    : 'Empieza con 09 y tiene 10 números'.tr;

/// Placas de auto (LBA-1234) y de moto (AB123C).
String? controlarPlaca(String? valor) =>
    RegExp(r'^[A-Z]{2,3}-?\d{3,4}[A-Z]?$')
        .hasMatch((valor ?? '').trim().toUpperCase())
    ? null
    : 'Revisa la placa, como ABC-1234'.tr;

String? controlarSector(String? valor) =>
    (valor ?? '').trim().length < 3 ? 'Escribe tu sector'.tr : null;
