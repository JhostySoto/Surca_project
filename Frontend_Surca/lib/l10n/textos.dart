import 'package:flutter/widgets.dart';

import '../models/producto.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Atajo para leer los textos: `context.textos.verTodos`.
extension TextosDeLaApp on BuildContext {
  /// Sin idiomas configurados (un widget probado por separado) usa el español.
  AppLocalizations get textos =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('es'));
}

/// Nombre de cada categoría en el idioma de la persona.
extension NombreDeCategoria on AppLocalizations {
  String categoria(Categoria c) => switch (c) {
    Categoria.hortalizas => categoriaHortalizas,
    Categoria.tuberculos => categoriaTuberculos,
    Categoria.legumbres => categoriaLegumbres,
    Categoria.cereales => categoriaCereales,
    Categoria.frutas => categoriaFrutas,
    Categoria.hierbas => categoriaHierbas,
    Categoria.lacteos => categoriaLacteos,
    Categoria.huevos => categoriaHuevos,
    Categoria.carnes => categoriaCarnes,
    Categoria.cafe => categoriaCafe,
    Categoria.dulces => categoriaDulces,
    Categoria.otros => categoriaOtros,
  };
}
