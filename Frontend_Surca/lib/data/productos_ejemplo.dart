import '../models/producto.dart';

/// Datos de muestra para trabajar sin la API: no son productos ni productores
/// reales. Los nombres de fincas y granjas son inventados (simulados).
/// Se reemplazarán por los que devuelva la API.
const productosEjemplo = <Producto>[
  Producto(
    id: 'p1',
    cantidadDisponible: 50,
    imagen: 'assets/images/productos/papa.jpg',
    nombre: 'Papa chola',
    categoria: Categoria.tuberculos,
    productor: 'Finca La Esperanza',
    precioCentavos: 45,
    unidad: 'libra',
    descripcion: 'Papa fresca de la sierra de Loja.',
    otraPresentacion: (
      unidad: 'unidad',
      precioCentavos: 10,
      cantidadDisponible: 200,
    ),
  ),
  Producto(
    id: 'p2',
    cantidadDisponible: 40,
    imagen: 'assets/images/productos/mango.jpg',
    nombre: 'Mango',
    categoria: Categoria.frutas,
    productor: 'Hacienda San Pedro',
    precioCentavos: 50,
    unidad: 'unidad',
    descripcion: 'Mango maduro y dulce.',
    otraPresentacion: (
      unidad: 'libra',
      precioCentavos: 60,
      cantidadDisponible: 30,
    ),
  ),
  Producto(
    id: 'p3',
    cantidadDisponible: 100,
    imagen: 'assets/images/productos/platano.jpg',
    nombre: 'Plátano verde',
    categoria: Categoria.frutas,
    productor: 'Hacienda San Pedro',
    precioCentavos: 15,
    unidad: 'unidad',
    descripcion: 'Plátano verde para patacones y bolones.',
    otraPresentacion: (
      unidad: 'libra',
      precioCentavos: 25,
      cantidadDisponible: 80,
    ),
  ),
  Producto(
    id: 'p4',
    cantidadDisponible: 12,
    imagen: 'assets/images/productos/queso.jpg',
    nombre: 'Queso fresco',
    categoria: Categoria.lacteos,
    productor: 'Granja El Mirador',
    precioCentavos: 350,
    unidad: 'unidad',
    descripcion: 'Queso fresco hecho con leche de la zona.',
    otraPresentacion: (
      unidad: 'libra',
      precioCentavos: 320,
      cantidadDisponible: 15,
    ),
  ),
  Producto(
    id: 'p5',
    cantidadDisponible: 8,
    imagen: 'assets/images/productos/huevos.jpg',
    nombre: 'Huevos de campo',
    categoria: Categoria.huevos,
    productor: 'Granja El Mirador',
    precioCentavos: 450,
    unidad: 'cubeta',
    descripcion: 'Cubeta de huevos de gallinas de campo.',
    otraPresentacion: (
      unidad: 'unidad',
      precioCentavos: 18,
      cantidadDisponible: 240,
    ),
  ),
];
