(function () {
  var datos = new URLSearchParams(location.search);
  var modo = datos.get('mode');
  var codigo = datos.get('oobCode');
  // La clave del proyecto la entrega el propio Firebase Hosting. La que venga en
  // la dirección se ignora: un enlace falso podría apuntar a otro proyecto.
  var llave;

  function el(id) { return document.getElementById(id); }
  function mostrar(clase, icono, titulo, texto) {
    el('tarjeta').className = clase;
    el('icono').textContent = icono;
    el('titulo').textContent = titulo;
    el('texto').textContent = texto;
    el('formulario').hidden = clase !== 'formulario';
  }
  function fallo(titulo, texto) { mostrar('error', '!', titulo, texto); }
  function llamar(accion, cuerpo) {
    return fetch('https://identitytoolkit.googleapis.com/v1/accounts:' + accion + '?key=' + encodeURIComponent(llave), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(cuerpo)
    });
  }
  var SIN_RED = 'Revisa tu conexión a internet y vuelve a abrir el enlace.';
  var VENCIDO = 'El enlace ya se usó o venció. Vuelve a Surca y pide otro correo.';

  // Los demás enlaces (por ejemplo, recuperar un correo cambiado) los sigue
  // atendiendo la página de Firebase.
  if (modo && modo !== 'verifyEmail' && modo !== 'resetPassword') {
    location.replace('https://surca-e132c.firebaseapp.com/__/auth/action' + location.search);
    return;
  }
  if (!codigo || !/^[A-Za-z0-9_-]{1,512}$/.test(codigo)) {
    fallo('Falta el enlace', 'Abre esta página desde el enlace que llegó a tu correo.');
    return;
  }

  fetch('/__/firebase/init.json').then(function (r) { return r.json(); }).then(function (config) {
    if (!config.apiKey) throw new Error('sin clave');
    llave = config.apiKey;
    if (modo === 'resetPassword') cambiarContrasena(); else activar();
  }).catch(function () { fallo('No se pudo abrir', SIN_RED); });

  function activar() {
  mostrar('cargando', '', 'Activando tu cuenta…', 'Espera un momento.');
  llamar('update', { oobCode: codigo }).then(function (r) {
    if (!r.ok) {
      fallo('No se pudo activar', 'El enlace ya se usó o venció. Vuelve a Surca: si la cuenta sigue sin activar, pide otro correo.');
      return;
    }
    // Se quita el código de la barra de direcciones.
    history.replaceState(null, '', location.pathname);
    mostrar('listo', '✓', '¡Cuenta activada!', 'Vuelve a Surca en tu teléfono. La app entra sola.');
  }).catch(function () {
    fallo('No se pudo activar', SIN_RED);
  });
  }

  function cambiarContrasena() {
    var nueva = el('nueva'), repetida = el('repetida'), ayuda = el('ayuda'), boton = el('guardar');

    // Primero se comprueba el enlace, para no pedir una contraseña en vano.
    llamar('resetPassword', { oobCode: codigo }).then(function (r) {
      if (!r.ok) { fallo('No se puede cambiar', VENCIDO); return; }
      return r.json().then(function (cuenta) {
        mostrar('formulario', '', 'Crea tu contraseña nueva', 'Para la cuenta ' + cuenta.email);
        nueva.focus();
      });
    }).catch(function () { fallo('No se puede cambiar', SIN_RED); });

    el('ver').addEventListener('change', function (e) {
      nueva.type = repetida.type = e.target.checked ? 'text' : 'password';
    });

    el('formulario').addEventListener('submit', function (e) {
      e.preventDefault();
      if (nueva.value.length < 8) { ayuda.textContent = 'Usa al menos 8 caracteres.'; nueva.focus(); return; }
      if (nueva.value !== repetida.value) { ayuda.textContent = 'Las dos contraseñas no son iguales.'; repetida.focus(); return; }
      ayuda.textContent = '';
      boton.disabled = true;
      boton.textContent = 'Guardando…';
      llamar('resetPassword', { oobCode: codigo, newPassword: nueva.value }).then(function (r) {
        if (!r.ok) { fallo('No se pudo cambiar', VENCIDO); return; }
        nueva.value = repetida.value = '';
        history.replaceState(null, '', location.pathname);
        mostrar('listo', '✓', '¡Contraseña cambiada!', 'Vuelve a Surca e ingresa con tu contraseña nueva.');
      }).catch(function () {
        boton.disabled = false;
        boton.textContent = 'Guardar contraseña';
        ayuda.textContent = 'No se pudo guardar. Revisa tu conexión e inténtalo otra vez.';
      });
    });
  }
})();
