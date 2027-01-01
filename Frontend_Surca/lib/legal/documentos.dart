/// Textos legales de Surca: términos y condiciones, política de privacidad y
/// política de cookies, en español y en inglés.
///
/// IMPORTANTE: es un borrador del proyecto integrador. Antes de publicar la
/// app hay que revisarlo con el docente, el cliente y, si hace falta, con una
/// persona del área legal. Los plazos de conservación son una propuesta.
library;

enum TipoLegal { terminos, privacidad, cookies }

/// Un apartado del documento. Puede traer párrafos y, además, filas de dos
/// columnas (dato y plazo, o cookie y para qué sirve).
class SeccionLegal {
  const SeccionLegal(
    this.titulo, {
    this.parrafos = const [],
    this.filas = const [],
    this.cierre = const [],
  });

  final String titulo;
  final List<String> parrafos;
  final List<(String, String)> filas;

  /// Párrafos que van después de las filas.
  final List<String> cierre;
}

class DocumentoLegal {
  const DocumentoLegal(this.titulo, this.introduccion, this.secciones);

  final String titulo;
  final String introduccion;
  final List<SeccionLegal> secciones;
}

abstract final class TextosLegales {
  /// Cambia cuando cambia el contenido de algún documento.
  static const version = '1.0';

  /// Desde cuándo rigen estos textos.
  static final vigencia = DateTime(2026, 12, 15);

  /// Cuánto dura la elección de cookies antes de volver a preguntar.
  static const mesesEleccionCookies = 12;

  /// Canal de contacto para ejercer los derechos de los datos personales.
  /// Falta definirlo con el cliente; mientras tanto se avisa en el texto.
  static const contacto = '';

  static DocumentoLegal de(TipoLegal tipo, {required bool ingles}) =>
      switch ((tipo, ingles)) {
        (TipoLegal.terminos, false) => _terminosEs,
        (TipoLegal.terminos, true) => _terminosEn,
        (TipoLegal.privacidad, false) => _privacidadEs,
        (TipoLegal.privacidad, true) => _privacidadEn,
        (TipoLegal.cookies, false) => _cookiesEs,
        (TipoLegal.cookies, true) => _cookiesEn,
      };
}

const _contactoEs =
    'Para ejercerlos, escribe al equipo de Surca por el canal de contacto que '
    'se publicará en la tienda de aplicaciones. Respondemos en un máximo de 15 '
    'días.';
const _contactoEn =
    'To use them, write to the Surca team through the contact channel that '
    'will be published in the app store. We answer within 15 days.';

// ---------------------------------------------------------------------------
// Términos y condiciones
// ---------------------------------------------------------------------------

const _terminosEs = DocumentoLegal(
  'Términos y condiciones',
  'Estas reglas explican cómo se usa Surca. Al crear una cuenta aceptas '
      'cumplirlas.',
  [
    SeccionLegal(
      '1. Qué es Surca',
      parrafos: [
        'Surca es una aplicación que conecta a productores locales de Loja '
            'con compradores, sin intermediarios. El productor publica su '
            'catálogo y el comprador hace sus pedidos.',
        'Surca es un proyecto integrador de la Universidad Internacional del '
            'Ecuador (UIDE), sede Loja. Esta es una versión de prueba: los '
            'productos, precios y cuentas de ejemplo son simulados.',
      ],
    ),
    SeccionLegal(
      '2. Aceptación',
      parrafos: [
        'Para crear una cuenta debes marcar la casilla que acepta estos '
            'términos y la política de privacidad. Si no estás de acuerdo, '
            'puedes mirar el catálogo sin cuenta, pero no podrás pedir ni '
            'publicar.',
        'Debes ser mayor de 18 años y dar datos verdaderos.',
      ],
    ),
    SeccionLegal(
      '3. Tu cuenta',
      parrafos: [
        'Eres responsable de tu clave y de lo que se haga con tu cuenta. Si '
            'crees que alguien más entró, cambia tu clave y avísanos.',
        'Cada persona tiene un tipo de cuenta: comprador, productor, '
            'repartidor o administrador.',
      ],
    ),
    SeccionLegal(
      '4. Si compras',
      parrafos: [
        'Cuando haces un pedido, el productor decide si lo confirma o lo '
            'rechaza. Los precios y las existencias los fija el productor.',
        'Revisa bien lo que pides: la cantidad, la unidad y el total.',
      ],
    ),
    SeccionLegal(
      '5. Si vendes',
      parrafos: [
        'Publica solo productos que tú cultivas o produces, con información '
            'veraz: nombre, precio, unidad y cantidad disponible. Mantén tus '
            'existencias al día.',
        'Eres responsable de la calidad, el estado y la entrega de lo que '
            'vendes, y de cumplir las normas que te correspondan, como las '
            'sanitarias y las tributarias.',
      ],
    ),
    SeccionLegal(
      '6. Si repartes',
      parrafos: [
        'Debes dar tus datos reales y tener los permisos que exige tu '
            'vehículo, como la licencia de conducir. Entrega los pedidos con '
            'cuidado y a tiempo.',
      ],
    ),
    SeccionLegal(
      '7. Pagos',
      parrafos: [
        'Surca no cobra ni guarda dinero. El pago es un acuerdo entre '
            'comprador y productor, por ejemplo con una transferencia a la '
            'cuenta que el productor indica. En esta versión de prueba los '
            'pagos son simulados.',
        'Surca no emite facturas. Si tu venta las necesita, es tu '
            'responsabilidad como productor.',
      ],
    ),
    SeccionLegal(
      '8. Lo que publicas',
      parrafos: [
        'Las fotos y descripciones que subas deben ser tuyas o tener permiso '
            'para usarlas. Nos das permiso para mostrarlas dentro de Surca '
            'mientras tu producto esté publicado.',
      ],
    ),
    SeccionLegal(
      '9. Lo que no se permite',
      parrafos: [
        'Engañar con la información o los precios, vender productos '
            'prohibidos o en mal estado, insultar o acosar a otras personas, '
            'usar cuentas ajenas, intentar entrar a lo que no te corresponde '
            'o dañar el funcionamiento de la app.',
      ],
    ),
    SeccionLegal(
      '10. Responsabilidad de Surca',
      parrafos: [
        'Surca pone la herramienta para que se encuentren. No vende los '
            'productos ni garantiza su calidad, y no responde por acuerdos '
            'entre compradores, productores y repartidores. Hacemos lo '
            'posible para que la app funcione, pero puede haber cortes o '
            'errores.',
      ],
    ),
    SeccionLegal(
      '11. Suspender o cerrar una cuenta',
      parrafos: [
        'Podemos suspender una cuenta que incumpla estas reglas. Tú puedes '
            'pedir que cerremos tu cuenta cuando quieras. Qué pasa con tus '
            'datos al cerrarla está en la política de privacidad.',
      ],
    ),
    SeccionLegal(
      '12. Cambios y ley aplicable',
      parrafos: [
        'Si cambiamos estos términos, te avisaremos en la app y te pediremos '
            'aceptar la nueva versión. Estos términos se rigen por las leyes '
            'de la República del Ecuador.',
      ],
    ),
  ],
);

const _terminosEn = DocumentoLegal(
  'Terms and Conditions',
  'These rules explain how Surca is used. By creating an account you agree '
      'to follow them.',
  [
    SeccionLegal(
      '1. What Surca is',
      parrafos: [
        'Surca is an app that connects local producers in Loja with buyers, '
            'with no middlemen. Producers publish their catalog and buyers '
            'place their orders.',
        'Surca is a capstone project of the Universidad Internacional del '
            'Ecuador (UIDE), Loja campus. This is a test version: the sample '
            'products, prices and accounts are simulated.',
      ],
    ),
    SeccionLegal(
      '2. Acceptance',
      parrafos: [
        'To create an account you must tick the box that accepts these terms '
            'and the privacy policy. If you do not agree, you can browse the '
            'catalog without an account, but you will not be able to order '
            'or publish.',
        'You must be over 18 and give true information.',
      ],
    ),
    SeccionLegal(
      '3. Your account',
      parrafos: [
        'You are responsible for your password and for what is done with '
            'your account. If you think someone else got in, change your '
            'password and tell us.',
        'Each person has an account type: buyer, producer, courier or '
            'administrator.',
      ],
    ),
    SeccionLegal(
      '4. If you buy',
      parrafos: [
        'When you place an order, the producer decides whether to confirm or '
            'reject it. Prices and stock are set by the producer.',
        'Check what you order: quantity, unit and total.',
      ],
    ),
    SeccionLegal(
      '5. If you sell',
      parrafos: [
        'Publish only products that you grow or make, with true information: '
            'name, price, unit and available quantity. Keep your stock up to '
            'date.',
        'You are responsible for the quality, condition and delivery of what '
            'you sell, and for following the rules that apply to you, such '
            'as health and tax rules.',
      ],
    ),
    SeccionLegal(
      '6. If you deliver',
      parrafos: [
        'You must give your real details and hold the permits your vehicle '
            'requires, such as a driver license. Deliver orders carefully '
            'and on time.',
      ],
    ),
    SeccionLegal(
      '7. Payments',
      parrafos: [
        'Surca does not charge or hold money. Payment is an agreement between '
            'buyer and producer, for example a transfer to the account the '
            'producer gives. In this test version payments are simulated.',
        'Surca does not issue invoices. If your sale needs one, that is your '
            'responsibility as a producer.',
      ],
    ),
    SeccionLegal(
      '8. What you publish',
      parrafos: [
        'Photos and descriptions you upload must be yours or you must have '
            'permission to use them. You allow us to show them inside Surca '
            'while your product is published.',
      ],
    ),
    SeccionLegal(
      '9. What is not allowed',
      parrafos: [
        'Misleading with information or prices, selling prohibited or '
            'spoiled products, insulting or harassing other people, using '
            'other people\'s accounts, trying to get into what is not yours, '
            'or harming how the app works.',
      ],
    ),
    SeccionLegal(
      '10. Surca\'s responsibility',
      parrafos: [
        'Surca provides the tool so people can find each other. It does not '
            'sell the products or guarantee their quality, and it is not '
            'responsible for agreements between buyers, producers and '
            'couriers. We do our best to keep the app working, but there may '
            'be outages or errors.',
      ],
    ),
    SeccionLegal(
      '11. Suspending or closing an account',
      parrafos: [
        'We may suspend an account that breaks these rules. You can ask us to '
            'close your account at any time. What happens to your data when '
            'it is closed is in the privacy policy.',
      ],
    ),
    SeccionLegal(
      '12. Changes and applicable law',
      parrafos: [
        'If we change these terms, we will tell you in the app and ask you to '
            'accept the new version. These terms are governed by the laws of '
            'the Republic of Ecuador.',
      ],
    ),
  ],
);

// ---------------------------------------------------------------------------
// Política de privacidad
// ---------------------------------------------------------------------------

const _privacidadEs = DocumentoLegal(
  'Política de privacidad',
  'Aquí explicamos qué datos personales usa Surca, para qué, con quién los '
      'compartimos y por cuánto tiempo los guardamos. Seguimos la Ley '
      'Orgánica de Protección de Datos Personales (LOPDP) del Ecuador.',
  [
    SeccionLegal(
      '1. Quién es responsable',
      parrafos: [
        'El equipo de Surca (estudiantes de Ingeniería en Tecnologías de la '
            'Información de la UIDE, sede Loja) es quien decide cómo se usan '
            'tus datos en esta app.',
        'Esta es una versión de prueba. Los datos de ejemplo del catálogo y '
            'de los pagos son simulados y no pertenecen a personas reales.',
      ],
    ),
    SeccionLegal(
      '2. Qué datos recogemos',
      filas: [
        (
          'Todas las cuentas',
          'Nombre, correo, tipo de cuenta, y si quieres, teléfono y sector. '
              'Tu clave la guarda el servicio de acceso (Firebase), no la '
              'vemos.',
        ),
        (
          'Con Google',
          'Tu nombre y tu correo, que nos da tu cuenta de Google.',
        ),
        (
          'Compradores',
          'Tus pedidos; si pides envío, tu dirección, cantón y celular; y, si '
              'pagas por transferencia, la foto del comprobante.',
        ),
        (
          'Productores',
          'Datos del local (nombre, tipo, origen, historia, teléfono), tus '
              'productos con fotos y precios, y la cuenta bancaria donde '
              'recibes transferencias.',
        ),
        (
          'Repartidores',
          'Nombre, cédula, teléfono, correo, vehículo y placa, licencia, '
              'sector y horarios.',
        ),
        (
          'De uso',
          'Datos técnicos para que la app funcione y sea segura, como los '
              'intentos de entrada fallidos.',
        ),
      ],
      cierre: [
        'No recogemos tu ubicación, tus contactos ni tus fotos de la '
            'galería. Solo se usa la foto que tú eliges subir.',
      ],
    ),
    SeccionLegal(
      '3. Para qué los usamos',
      parrafos: [
        'Para crear tu cuenta y que puedas entrar, mostrar el catálogo, '
            'hacer y atender pedidos, coordinar entregas y estimar cuánta '
            'demanda habrá de cada producto (con pedidos sin nombres ni '
            'correos).',
        'Los usamos porque nos diste tu consentimiento al marcar la casilla '
            'de aceptación y porque son necesarios para darte el servicio. No '
            'los usamos para publicidad ni los vendemos.',
      ],
    ),
    SeccionLegal(
      '4. Con quién los compartimos',
      parrafos: [
        'Con el productor se comparte tu nombre y lo que pediste para que '
            'pueda atenderte. A ti se te muestra el nombre y el teléfono del '
            'local.',
        'Si pides envío, los repartidores aprobados de tu cantón ven la '
            'dirección y los productos. Solo quien toma tu pedido ve además '
            'tu nombre y tu celular.',
        'Usamos servicios técnicos de Google (Firebase) para el acceso y el '
            'almacenamiento, y un servidor propio para la API. Esos '
            'proveedores pueden tener sus servidores fuera del Ecuador.',
        'El mapa de las entregas se descarga de OpenStreetMap, que al hacerlo '
            'recibe la dirección IP de tu equipo. No le enviamos tu nombre ni '
            'tus pedidos.',
        'Solo entregaremos datos a una autoridad si la ley lo exige.',
      ],
    ),
    SeccionLegal(
      '5. Cuánto tiempo guardamos tus datos',
      parrafos: [
        'Guardamos tus datos solo el tiempo que hace falta. Cuando pasa el '
            'plazo, se borran o se dejan sin nombre para que no se pueda '
            'saber de quién eran.',
      ],
      filas: [
        (
          'Datos de la cuenta',
          'Mientras tu cuenta esté activa. Si la eliminas, los borramos en '
              'máximo 30 días.',
        ),
        (
          'Cuenta sin uso',
          'Si pasas 12 meses sin entrar, te avisamos por correo y, si no la '
              'reactivas, la eliminamos.',
        ),
        (
          'Pedidos',
          '1 año desde la fecha del pedido. Luego se borran o se dejan sin '
              'nombre.',
        ),
        (
          'Fotos de comprobantes de pago',
          '12 meses desde la fecha del pedido.',
        ),
        (
          'Datos del local y cuenta bancaria del productor',
          'Mientras tengas cuenta de productor. La cuenta bancaria se borra '
              'apenas la quitas o eliminas tu cuenta.',
        ),
        (
          'Datos del repartidor',
          'Mientras sigas como repartidor. Al retirarte, los borramos en '
              'máximo 30 días.',
        ),
        (
          'Sesión abierta en tu equipo',
          'Hasta que cierres sesión. Se cierra sola tras 1 hora sin usar la app.',
        ),
        ('Registros de seguridad', '12 meses.'),
        (
          'Tu elección de cookies',
          '12 meses; después te volvemos a preguntar.',
        ),
      ],
      cierre: [
        'Si una ley nos obliga a guardar algún dato por más tiempo, lo '
            'guardaremos solo por ese plazo y te lo diremos.',
      ],
    ),
    SeccionLegal(
      '6. Tus derechos',
      parrafos: [
        'Según la LOPDP puedes pedir ver tus datos, corregirlos o '
            'actualizarlos, eliminarlos, oponerte a que los usemos, '
            'suspender su uso, recibir una copia para llevarla a otro '
            'servicio y no ser objeto de decisiones tomadas solo por un '
            'sistema automático.',
        'Muchos cambios los haces tú mismo desde Perfil > Editar perfil. '
            'Para lo demás, usa el canal de contacto.',
        _contactoEs,
      ],
    ),
    SeccionLegal(
      '7. Cómo los protegemos',
      parrafos: [
        'Las conexiones van cifradas, el acceso usa un servicio especializado '
            'y cada persona solo ve los datos de su rol. Aun así, ningún '
            'sistema es perfecto: si hubiera una filtración que te afecte, te '
            'lo diremos.',
      ],
    ),
    SeccionLegal(
      '8. Menores de edad',
      parrafos: [
        'Surca es para mayores de 18 años. Si descubrimos una cuenta de una '
            'persona menor de edad, la cerraremos y borraremos sus datos.',
      ],
    ),
    SeccionLegal(
      '9. Cambios y reclamos',
      parrafos: [
        'Si cambiamos esta política, te lo avisaremos en la app. Si crees '
            'que no respetamos tus derechos, puedes escribirnos y también '
            'presentar un reclamo ante la autoridad de protección de datos '
            'personales del Ecuador.',
      ],
    ),
  ],
);

const _privacidadEn = DocumentoLegal(
  'Privacy Policy',
  'Here we explain which personal data Surca uses, what for, who we share it '
      'with and how long we keep it. We follow Ecuador\'s Organic Law on '
      'Personal Data Protection (LOPDP).',
  [
    SeccionLegal(
      '1. Who is responsible',
      parrafos: [
        'The Surca team (Information Technology Engineering students at '
            'UIDE, Loja campus) decides how your data is used in this app.',
        'This is a test version. The sample catalog and payment data are '
            'simulated and do not belong to real people.',
      ],
    ),
    SeccionLegal(
      '2. What data we collect',
      filas: [
        (
          'All accounts',
          'Name, email, account type and, if you want, phone and area. Your '
              'password is kept by the sign-in service (Firebase); we cannot '
              'see it.',
        ),
        (
          'With Google',
          'Your name and email, which your Google account gives us.',
        ),
        (
          'Buyers',
          'Your orders; if you ask for delivery, your address, canton and '
              'mobile; and, if you pay by transfer, the photo of the receipt.',
        ),
        (
          'Producers',
          'Shop details (name, type, origin, story, phone), your products '
              'with photos and prices, and the bank account where you '
              'receive transfers.',
        ),
        (
          'Couriers',
          'Name, ID number, phone, email, vehicle and plate, license, area '
              'and schedule.',
        ),
        (
          'Usage',
          'Technical data so the app works and stays safe, such as failed '
              'sign-in attempts.',
        ),
      ],
      cierre: [
        'We do not collect your location, your contacts or your gallery '
            'photos. Only the photo you choose to upload is used.',
      ],
    ),
    SeccionLegal(
      '3. What we use it for',
      parrafos: [
        'To create your account and let you sign in, show the catalog, place '
            'and handle orders, coordinate deliveries and estimate how much '
            'demand each product will have (using orders without names or '
            'emails).',
        'We use it because you gave your consent by ticking the acceptance '
            'box and because it is needed to give you the service. We do not '
            'use it for advertising and we do not sell it.',
      ],
    ),
    SeccionLegal(
      '4. Who we share it with',
      parrafos: [
        'If you ask for delivery, approved couriers in your canton see the '
            'address and the products. Only the one who takes your order also '
            'sees your name and mobile.',
        'The producer gets your name and what you ordered so they can serve '
            'you. You see the shop\'s name and phone.',
        'We use Google technical services (Firebase) for sign-in and '
            'storage, and our own server for the API. Those providers may '
            'have servers outside Ecuador.',
        'The delivery map is downloaded from OpenStreetMap, which receives '
            'your device\'s IP address when doing so. We do not send it your '
            'name or your orders.',
        'We will only give data to an authority if the law requires it.',
      ],
    ),
    SeccionLegal(
      '5. How long we keep your data',
      parrafos: [
        'We keep your data only as long as needed. When the period ends, it '
            'is deleted or stripped of names so it cannot be traced back to '
            'you.',
      ],
      filas: [
        (
          'Account data',
          'While your account is active. If you delete it, we erase the data '
              'within 30 days.',
        ),
        (
          'Unused account',
          'If you do not sign in for 12 months, we email you and, if you do '
              'not reactivate it, we delete it.',
        ),
        (
          'Orders',
          '1 year from the order date. Then they are deleted or stripped of '
              'names.',
        ),
        ('Payment receipt photos', '12 months from the order date.'),
        (
          'Shop details and producer bank account',
          'While you have a producer account. The bank account is deleted as '
              'soon as you remove it or delete your account.',
        ),
        (
          'Courier data',
          'While you remain a courier. When you leave, we delete it within '
              '30 days.',
        ),
        (
          'Session open on your device',
          'Until you sign out. It closes by itself after 1 hour without using the app.',
        ),
        ('Security logs', '12 months.'),
        ('Your cookie choice', '12 months; after that we ask you again.'),
      ],
      cierre: [
        'If a law requires us to keep some data longer, we will keep it only '
            'for that period and tell you.',
      ],
    ),
    SeccionLegal(
      '6. Your rights',
      parrafos: [
        'Under the LOPDP you can ask to see your data, correct or update it, '
            'delete it, object to our use of it, suspend its use, receive a '
            'copy to take to another service, and not be subject to '
            'decisions made only by an automated system.',
        'You can make many changes yourself in Profile > Edit profile. For '
            'anything else, use the contact channel.',
        _contactoEn,
      ],
    ),
    SeccionLegal(
      '7. How we protect it',
      parrafos: [
        'Connections are encrypted, sign-in uses a specialized service and '
            'each person only sees the data for their role. Still, no system '
            'is perfect: if a leak affects you, we will tell you.',
      ],
    ),
    SeccionLegal(
      '8. Minors',
      parrafos: [
        'Surca is for people over 18. If we find an account of a minor, we '
            'will close it and delete its data.',
      ],
    ),
    SeccionLegal(
      '9. Changes and complaints',
      parrafos: [
        'If we change this policy, we will tell you in the app. If you think '
            'we are not respecting your rights, you can write to us and also '
            'file a complaint with Ecuador\'s personal data protection '
            'authority.',
      ],
    ),
  ],
);

// ---------------------------------------------------------------------------
// Política de cookies
// ---------------------------------------------------------------------------

const _cookiesEs = DocumentoLegal(
  'Política de cookies',
  'En la versión web, Surca guarda pequeños datos en tu navegador. Aquí '
      'decimos cuáles son y cómo elegir.',
  [
    SeccionLegal(
      '1. Qué son',
      parrafos: [
        'Las cookies y el almacenamiento local son archivos pequeños que el '
            'navegador guarda para que una página recuerde cosas. La app del '
            'teléfono no usa cookies.',
      ],
    ),
    SeccionLegal(
      '2. Qué usamos',
      filas: [
        (
          'Necesarias',
          'Mantienen tu sesión iniciada y recuerdan tu elección sobre '
              'cookies. Sin ellas la web no funciona. No se pueden '
              'desactivar.',
        ),
        (
          'Preferencias',
          'Recuerdan tu idioma y si usas el modo oscuro. Solo se guardan si '
              'las aceptas.',
        ),
      ],
      cierre: [
        'No usamos cookies de publicidad ni de analítica, y no seguimos lo '
            'que haces en otras páginas.',
      ],
    ),
    SeccionLegal(
      '3. Cuánto duran',
      filas: [
        ('Tu elección de cookies', '12 meses.'),
        (
          'Idioma y modo oscuro',
          'Hasta que cambies tu elección o borres los datos del navegador.',
        ),
        (
          'Sesión iniciada',
          'Hasta que cierres sesión, o tras 1 hora sin usar la app.',
        ),
      ],
    ),
    SeccionLegal(
      '4. Cómo cambiar tu elección',
      parrafos: [
        'Puedes cambiarla cuando quieras desde Perfil > Configuración > '
            'Preferencias de cookies, o desde el enlace al pie de la '
            'bienvenida. También puedes borrar los datos desde los ajustes '
            'de tu navegador.',
      ],
    ),
  ],
);

const _cookiesEn = DocumentoLegal(
  'Cookie Policy',
  'In the web version, Surca stores small pieces of data in your browser. '
      'Here we say which ones and how to choose.',
  [
    SeccionLegal(
      '1. What they are',
      parrafos: [
        'Cookies and local storage are small files that the browser keeps so '
            'a page can remember things. The phone app does not use cookies.',
      ],
    ),
    SeccionLegal(
      '2. What we use',
      filas: [
        (
          'Necessary',
          'They keep you signed in and remember your cookie choice. The web '
              'does not work without them. They cannot be turned off.',
        ),
        (
          'Preferences',
          'They remember your language and whether you use dark mode. They '
              'are only stored if you accept them.',
        ),
      ],
      cierre: [
        'We do not use advertising or analytics cookies, and we do not track '
            'what you do on other sites.',
      ],
    ),
    SeccionLegal(
      '3. How long they last',
      filas: [
        ('Your cookie choice', '12 months.'),
        (
          'Language and dark mode',
          'Until you change your choice or clear your browser data.',
        ),
        (
          'Signed-in session',
          'Until you sign out, or after 1 hour without using the app.',
        ),
      ],
    ),
    SeccionLegal(
      '4. How to change your choice',
      parrafos: [
        'You can change it at any time from Profile > Settings > Cookie '
            'preferences, or from the link at the bottom of the welcome '
            'screen. You can also clear the data from your browser settings.',
      ],
    ),
  ],
);
