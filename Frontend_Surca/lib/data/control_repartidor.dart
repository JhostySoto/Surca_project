/// Control de los datos del registro de repartidor. Cada función devuelve el
/// aviso para la persona, o null si el dato está bien.
library;

import 'package:flutter/services.dart';

import '../l10n/traductor.dart';

const _letras = 'a-zA-ZáéíóúàèìòùäëïöüâêîôûñçÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÑÇ';

/// Lo que se puede teclear en un nombre: ni números, ni signos, ni código.
List<TextInputFormatter> filtrosNombre() => [
  FilteringTextInputFormatter.allow(RegExp("[$_letras' .-]")),
  LengthLimitingTextInputFormatter(60),
];

/// Palabras que no son nombres: parentescos, bromas y groserías. Van sin
/// tildes. La misma lista está en el servidor (routes/usuarios.ts).
const _noSonNombres = {
  'mama',
  'papa',
  'mami',
  'papi',
  'mamita',
  'papito',
  'abuelo',
  'abuela',
  'abuelito',
  'abuelita',
  'tio',
  'tia',
  'hijo',
  'hija',
  'nombre',
  'apellido',
  'anonimo',
  'nadie',
  'fulano',
  'fulana',
  'mengano',
  'zutano',
  'admin',
  'administrador',
  'asdf',
  'qwerty',
  'lol',
  'xd',
  'troll',
  'bot',
  'null',
  'undefined',
  'jaja',
  'jajaja',
  'jeje',
  'jejeje',
  'jiji',
  'jijiji',
  'jojo',
  'puta',
  'puto',
  'mierda',
  'verga',
  'pendejo',
  'pendeja',
  'idiota',
  'estupido',
  'estupida',
  'imbecil',
  'huevon',
  'cabron',
  'culo',
  'pene',
  'vagina',
  'chucha',
  'maricon',
  'marica',
  'perra',
  'zorra',
  'carajo',
  'cojudo',
  'longo',
};

String _sinTildes(String texto) {
  const con = 'áéíóúàèìòùäëïöüâêîôû';
  const sin = 'aeiouaeiouaeiouaeiou';
  return texto.toLowerCase().split('').map((c) {
    final i = con.indexOf(c);
    return i < 0 ? c : sin[i];
  }).join();
}

/// Nombre y apellido. No puede saber si es el verdadero, pero sí descartar lo
/// que claramente es teclear al azar: palabras sin vocales, la misma letra
/// tres veces o cinco consonantes seguidas.
String? controlarNombre(String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isNotEmpty && !RegExp("^[$_letras' .-]+\$").hasMatch(texto)) {
    return 'El nombre solo lleva letras'.tr;
  }
  final partes = texto.split(RegExp(r'\s+'));
  if (partes.where((p) => p.length >= 2).length < 2) {
    return 'Escribe tu nombre y apellido'.tr;
  }
  const vocales = 'aeiouyáéíóúàèìòùäëïöüâêîôû';
  final raro = partes.any((parte) {
    final p = parte.toLowerCase();
    return (p.length >= 2 && !p.split('').any(vocales.contains)) ||
        RegExp(r'(.)\1\1').hasMatch(p) ||
        RegExp('[bcdfghjklmnñpqrstvwxz]{5}').hasMatch(p);
  });
  final planas = [
    for (final parte in partes) _sinTildes(parte).replaceAll('.', ''),
  ];
  // También "Juan Juan": todas las palabras iguales.
  final broma =
      planas.any(_noSonNombres.contains) || planas.toSet().length == 1;
  return raro || broma ? 'Revisa tu nombre: no parece real'.tr : null;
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
