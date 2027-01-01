"""Mascota de Surca en 3D estilo arcilla, modelada desde cero.

El personaje se describe con figuras 3D que se funden suavemente y tiene un
esqueleto (cuerpo, cabeza, hombros, codo, muñeca, canasta, hojas y pies). Se
dibuja trazando rayos con numpy.

    python herramientas/mascota.py prueba SALIDA.png 0 1.5 3.6
    python herramientas/mascota.py animacion assets/images
"""
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image, ImageDraw, ImageFont

F = np.float32
ANCHO, ALTO = 450, 495
FPS, SEGUNDOS, DURA_SALUDO = 20, 5.0, 3.0
CALIDAD = 60


def v(*a):
    return np.array(a, dtype=F)


def rgb(h):
    # A luz lineal, para iluminar bien.
    return (v(int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)) / 255) ** 2.2


def paso(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def largo(p):
    return np.sqrt(np.einsum('ij,ij->i', p, p))


# ---------------------------------------------------------------- arcilla
RED = np.random.default_rng(7).random((32, 32, 32)).astype(F) * 2 - 1


def ruido(p, escala):
    """Ruido suave entre -1 y 1."""
    q = p * escala + 11.3
    i = np.floor(q).astype(np.int32)
    f = q - i
    f = f * f * (3 - 2 * f)
    i &= 31
    j = (i + 1) & 31
    x, y, z = i[:, 0], i[:, 1], i[:, 2]
    X, Y, Z = j[:, 0], j[:, 1], j[:, 2]
    fx, fy, fz = f[:, 0], f[:, 1], f[:, 2]
    a = RED[x, y, z] + (RED[X, y, z] - RED[x, y, z]) * fx
    b = RED[x, Y, z] + (RED[X, Y, z] - RED[x, Y, z]) * fx
    c = RED[x, y, Z] + (RED[X, y, Z] - RED[x, y, Z]) * fx
    d = RED[x, Y, Z] + (RED[X, Y, Z] - RED[x, Y, Z]) * fx
    ab = a + (b - a) * fy
    return ab + (c + (d - c) * fy - ab) * fz


def amasado(p):
    """Las huellas de los dedos en la plastilina."""
    return (.014 * ruido(p, 2.1) + .016 * (np.abs(ruido(p, 3.6)) - .3)
            ).astype(F)


# ---------------------------------------------------------------- figuras
def elipsoide(p, c, r):
    q = p - c
    k0 = largo(q / r)
    k1 = largo(q / (r * r))
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)


def esfera(p, c, r):
    return largo(p - c) - r


def cono(p, a, b, ra, rb):
    """Cápsula que cambia de grosor de un extremo al otro."""
    ab = b - a
    t = np.clip((p - a) @ ab / float(ab @ ab), 0, 1)
    return largo(p - a - t[:, None] * ab) - (ra + (rb - ra) * t)


def caja(p, c, m, r):
    q = np.abs(p - c) - (m - r)
    return largo(np.maximum(q, 0)) + np.minimum(q.max(axis=1), 0) - r


def aro(p, c, radio, grosor):
    q = p - c
    a = np.hypot(q[:, 0], q[:, 2]) - radio
    return np.hypot(a, q[:, 1]) - grosor


def unir(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


def girar(p, c, ang, i, j):
    """Gira los puntos en el plano (i, j) alrededor de `c`. `ang` puede variar
    punto a punto."""
    co, se = np.cos(ang), np.sin(ang)
    r = p.copy()
    a, b = p[:, i] - c[i], p[:, j] - c[j]
    r[:, i] = a * co - b * se + c[i]
    r[:, j] = a * se + b * co + c[j]
    return r


def girar_x(p, c, ang):
    return girar(p, c, ang, 2, 1)


def girar_y(p, c, ang):
    return girar(p, c, ang, 2, 0)


def girar_z(p, c, ang):
    return girar(p, c, ang, 0, 1)


def mover(q, c, ang):
    return girar_z(q[None, :], c, ang)[0]


def punto(origen, grados, lon, z=0.0):
    a = np.radians(grados)
    return origen + v(np.cos(a) * lon, np.sin(a) * lon, z)


# ---------------------------------------------------------------- materiales
(PIEL, GORRA, HOJA, HOJA_CLARA, CHALECO, MOCHILA, VERDE_OSCURO, OJO, BRILLO,
 MIMBRE, MAIZ, ZANAHORIA, TOMATE, VERDURA, CIERRE, BOCA, LENGUA,
 DIENTE) = range(18)

COLOR = np.stack([rgb(h) for h in (
    'EFE0BF', '2E5C3E', '5C9E3A', '8DBF62', '2C5A3A', '336343', '1E3F29',
    '1F1712', 'FFFFFF', 'BE8549', 'F2C230', 'E77E2B', 'CF3F2C', '4F8F36',
    '45584A', '4A211B', 'DE8175', 'FBF6E8')])
BRILLOSO = np.full(18, .045, dtype=F)
BRILLOSO[OJO] = .22
BRILLOSO[TOMATE] = .12

PIES = v(0, .2, 0)
CUELLO = v(0, 3.6, 0)
CABEZA, RCABEZA = v(0, 5.05, .05), v(1.86, 1.68, 1.62)
PANZA, RPANZA = v(0, 2.3, 0), v(1.55, 1.72, 1.34)
HOMBRO = v(1.3, 3.05, .1)
HOMBRO_I, CODO_I, MANO_I = v(-1.3, 3.05, .1), v(-2.0, 2.6, .5), v(-2.3, 1.9, .9)


class Pose:
    def __init__(self, t):
        """`t` son los segundos dentro de la vuelta. Todo es periódico."""
        vuelta = 2 * np.pi * t / SEGUNDOS
        u = t / DURA_SALUDO
        fuerza = float(paso(0, .2, u) * (1 - paso(.8, 1, u))) if u < 1 else 0.0
        fase = 2 * np.pi * t / .75
        w = (t - DURA_SALUDO) / (SEGUNDOS - DURA_SALUDO)
        alzar = float(paso(0, .3, w) * (1 - paso(.7, 1, w))) if w > 0 else 0.0

        # Se gira un poco para que se vea que es de bulto.
        self.giro = np.radians(15 * np.sin(vuelta - .5))
        self.cuerpo = np.radians(2.4 * np.sin(vuelta))
        self.cabeza = np.radians(4.5 * np.sin(vuelta - .9) - 5 * fuerza
                                 + 2.2 * fuerza * np.sin(fase - .6))
        self.hojas = np.radians(7 * np.sin(2 * vuelta)
                                + 10 * fuerza * np.sin(fase - 1.8)
                                + 6 * alzar * np.sin(2 * np.pi * t / .5 - 1))
        self.canasta = np.radians(
            7 * np.sin(vuelta - 1.5) + 4 * fuerza * np.sin(fase - 1.6)
            - 30 * alzar + 4 * alzar * np.sin(2 * np.pi * t / .5))
        self.pie = np.radians(17) * np.sin(2 * np.pi * w) ** 2 if w > 0 else 0.0

        # Ojos felices mientras saluda; luego los abre y parpadea.
        self.abiertos = 2.55 < t < 4.6
        self.ojos = min(1.0, abs(t - 3.6) / .13)

        brazo = -4 + 20 * fuerza + 6 * fuerza * np.sin(fase)
        ante = 30 + 32 * fuerza + 22 * fuerza * np.sin(fase - .7)
        mano = ante + 14 + 28 * fuerza * np.sin(fase - 1.6)
        self.ante = np.radians(ante - 50)
        self.codo = punto(HOMBRO, brazo, .85, .15)
        self.muneca = punto(self.codo, ante, .8, .12)
        self.palma = punto(self.muneca, mano, .26, .02)
        self.dedos = [
            (punto(self.palma, mano + d, .18), punto(self.palma, mano + d, lon))
            for d, lon in ((38, .55), (2, .6), (-34, .55))
        ]
        self.pulgar = (punto(self.palma, mano + 98, .16),
                       punto(self.palma, mano + 86, .48, .05))
        self.codo_i = mover(CODO_I, HOMBRO_I, self.canasta)
        self.mano_i = mover(MANO_I, HOMBRO_I, self.canasta)


def cuerpo_local(p, pose):
    """Deshace el giro y el vaivén: los pies quedan quietos en el piso."""
    suelo = girar_y(p, PIES, -pose.giro)
    q = girar_z(suelo, v(0, .5, 0), -pose.cuerpo * paso(.6, 1.9, suelo[:, 1]))
    return suelo, q


def cabeza_local(p, pose):
    return girar_z(p, CUELLO, -pose.cabeza * paso(3.0, 4.2, p[:, 1]))


def torso(p):
    return unir(elipsoide(p, PANZA, RPANZA), elipsoide(p, CABEZA, RCABEZA), .45)


def cara(x, y, fuera=.0):
    """Un punto sobre la superficie de la cara."""
    k = 1 - (x / RCABEZA[0]) ** 2 - ((y - CABEZA[1]) / RCABEZA[1]) ** 2
    return v(x, y, CABEZA[2] + RCABEZA[2] * np.sqrt(max(k, 0)) + fuera)


def frente(x, y, fuera=.0):
    """Un punto sobre el frente del chaleco."""
    k = 1 - (x / RPANZA[0]) ** 2 - ((y - PANZA[1]) / RPANZA[1]) ** 2
    return v(x, y, RPANZA[2] * np.sqrt(max(k, 0)) + fuera)


def escena(p, pose):
    """Distancia a la superficie y material de cada punto."""
    suelo, p = cuerpo_local(p, pose)
    n = len(p)
    d = np.full(n, 1e3, dtype=F)
    m = np.zeros(n, dtype=np.int8)

    def poner(nueva, mat, sel=None):
        if sel is None:
            mejor = nueva < d
            d[mejor] = nueva[mejor]
            m[mejor] = mat
        else:
            mejor = nueva < d[sel]
            idx = sel[mejor]
            d[idx] = nueva[mejor]
            m[idx] = mat

    def zona(c, radio):
        """Solo calcula las piezas cerca de los puntos; lejos usa una esfera."""
        lejos = largo(p - c) - radio
        # El margen es amplio para que no ensucie sombras ni rincones.
        sel = np.nonzero(lejos < 1.6)[0]
        fuera = lejos >= 1.6
        d[fuera] = np.minimum(d[fuera], lejos[fuera])
        return sel

    h = cabeza_local(p, pose)
    cuerpo = torso(h)

    # Brazos: el que saluda y el de la canasta.
    brazo_d = unir(cono(p, HOMBRO - v(.35, 0, 0), pose.codo, .46, .37),
                   cono(p, pose.codo, pose.muneca, .37, .28), .14)
    mano = unir(cono(p, pose.muneca, pose.palma, .27, .33),
                esfera(p, pose.palma, .35), .1)
    for a, b in pose.dedos:
        mano = unir(mano, cono(p, a, b, .155, .135), .08)
    mano = unir(mano, cono(p, pose.pulgar[0], pose.pulgar[1], .16, .135), .09)
    brazo_d = unir(brazo_d, mano, .12)
    brazo_i = unir(cono(p, HOMBRO_I + v(.2, 0, 0), pose.codo_i, .45, .34),
                   cono(p, pose.codo_i, pose.mano_i, .34, .27), .14)
    brazo_i = unir(brazo_i, esfera(p, pose.mano_i, .37), .14)

    # Las huellas viajan con cada hueso para que no tiemblen al moverse.
    marca = amasado(h)
    marca_brazo = amasado(girar_z(p - (pose.codo - v(2.1, 3.1, .25)),
                                  v(2.1, 3.1, .25), -pose.ante))
    piel = unir(unir(cuerpo + marca, brazo_d + marca_brazo, .2),
                brazo_i + marca, .2)

    # Boca esculpida: un hueco con la fila de dientes y la lengua.
    hueco = np.maximum(elipsoide(h, cara(0, 4.42, .02), v(.46, .36, .34)),
                       h[:, 1] - 4.5)
    dentro = -hueco > piel
    piel = np.maximum(piel, -hueco)
    poner(piel, PIEL)
    m[dentro & (m == PIEL)] = BOCA
    poner(elipsoide(h, cara(0, 4.16, -.17), v(.27, .14, .18)), LENGUA)
    poner(caja(h, cara(0, 4.44, -.07), v(.25, .08, .06), .05), DIENTE)

    # Piernas y pies sobre el suelo quieto.
    for lado in (-1, 1):
        q = suelo
        if lado > 0 and pose.pie > 1e-3:
            q = girar_x(q, v(.75, .08, 0), -pose.pie * paso(1.0, .6, q[:, 1]))
        pierna = unir(cono(q, v(lado * .68, 1.4, 0), v(lado * .75, .45, .08),
                           .6, .46),
                      elipsoide(q, v(lado * .8, .3, .25), v(.52, .38, .68)), .2)
        poner(np.maximum(pierna + amasado(q), .02 - q[:, 1]), PIEL)

    # Chaleco cerrado, con escote en V, mangas y cierre.
    escote = np.maximum(p[:, 1] - (2.85 + 1.5 * np.abs(p[:, 0])), -p[:, 2])
    mangas = .08 - np.minimum(brazo_d, brazo_i)
    base = np.maximum.reduce([p[:, 1] - 3.62, 1.38 - p[:, 1], escote, mangas])
    poner(np.maximum(cuerpo - .13 + .7 * marca, base) - .02, CHALECO)
    cuello = np.hypot(cuerpo - .15, p[:, 1] - 3.58) - .17
    poner(np.maximum(cuello, escote - .05), CHALECO)
    pretina = np.hypot(cuerpo - .12, p[:, 1] - 1.45) - .13
    poner(pretina + .5 * marca, CHALECO)
    for lado in (-1, 1):
        # Solapa del escote.
        a, b = frente(lado * .5, 3.6, .2), frente(.02 * lado, 2.85, .17)
        poner(cono(p, a, b, .13, .1), CHALECO)
        # Correas de la mochila en los hombros.
        correa = np.maximum.reduce(
            [cuerpo - .24, np.abs(p[:, 0] - lado * 1.33) - .15,
             p[:, 1] - 3.65, 1.9 - p[:, 1], mangas]) - .03
        poner(correa + .6 * marca, MOCHILA)
        poner(cono(p, frente(lado * .72, 1.85, .14),
                   frente(lado * 1.02, 2.25, .14), .05, .05), VERDE_OSCURO)
    cierre = np.maximum.reduce(
        [cuerpo - .18, np.abs(p[:, 0]) - .055, -p[:, 2], p[:, 1] - 2.86,
         1.4 - p[:, 1]]) - .012 - .01 * np.sin(p[:, 1] * 50)
    poner(cierre, CIERRE)
    poner(caja(p, frente(0, 2.62, .22), v(.085, .22, .06), .05), CIERRE)

    # Mochila con bolsillo y asa.
    sel = zona(v(.3, 2.6, -1.4), 2.6)
    if len(sel):
        q = p[sel]
        poner(caja(q, v(.35, 2.6, -1.42), v(1.8, 1.2, .62), .45) + marca[sel],
              MOCHILA, sel)
        poner(caja(q, v(2.0, 2.2, -1.1), v(.34, .55, .45), .2), MOCHILA, sel)
        poner(caja(q, v(2.02, 2.68, -1.08), v(.38, .12, .5), .1),
              VERDE_OSCURO, sel)
        poner(caja(q, v(.35, 3.45, -1.45), v(1.82, .14, .66), .12),
              VERDE_OSCURO, sel)
        poner(aro(girar_x(q, v(0, 3.9, -1.45), np.pi / 2), v(.35, 3.9, -1.45),
                  .42, .09), VERDE_OSCURO, sel)

    # Gorra, insignia, hojas y ojos: van con la cabeza.
    sel = zona(v(0, 6.4, .2), 3.0)
    if len(sel):
        q = h[sel]

        def arco(cx, cy, rx, ry, desde, hasta, grueso):
            pts = [cara(cx + rx * np.cos(a), cy + ry * np.sin(a), .03)
                   for a in np.linspace(np.pi * desde, np.pi * hasta, 6)]
            for a, b in zip(pts, pts[1:]):
                poner(cono(q, a, b, grueso, grueso), OJO, sel)

        for lado in (-1, 1):
            x = lado * .8
            if not pose.abiertos:
                arco(x, 4.8, .3, .25, .1, .9, .085)
            elif pose.ojos < .35:
                arco(x, 4.95, .28, .12, 1.12, 1.88, .07)
            else:
                poner(elipsoide(q, cara(x, 4.9, -.04),
                                v(.22, .3 * pose.ojos, .14)), OJO, sel)
                if pose.ojos > .7:
                    poner(esfera(q, cara(x - .07, 5.03, .09), .075),
                          BRILLO, sel)
                    poner(esfera(q, cara(x + .08, 4.79, .085), .035),
                          BRILLO, sel)

        cupula = np.maximum(
            elipsoide(q, v(0, 5.86, -.03), v(1.68, 1.24, 1.6)),
            (5.96 - q[:, 1]) + .12 * q[:, 2])
        poner(cupula - .02 + amasado(q), GORRA, sel)
        # Las costuras.
        for x in (-.62, .62):
            costura = np.maximum.reduce(
                [np.abs(cupula - .015) - .022, np.abs(q[:, 0] - x * np.clip(
                    (7.2 - q[:, 1]) / 1.1, 0, 1)) - .022, -q[:, 2]])
            poner(costura - .006, VERDE_OSCURO, sel)
        visera = elipsoide(girar_x(q, v(0, 6.06, 1.1), .24),
                           v(0, 6.05, 1.5), v(1.38, .15, 1.0))
        poner(visera + .5 * amasado(q), GORRA, sel)

        # Insignia: un brote pequeño al frente.
        z = 1.55
        poner(cono(q, v(0, 6.38, z + .02), v(0, 6.62, z - .04), .055, .055),
              HOJA_CLARA, sel)
        for lado in (-1, 1):
            c = v(lado * .24, 6.7, z - .07)
            poner(elipsoide(girar_z(q, c, -lado * .45), c, v(.27, .13, .1)),
                  HOJA_CLARA, sel)

        # Las dos hojas grandes, con su nervio.
        base_h = v(0, 7.5, 0)
        poner(esfera(q, v(0, 7.08, -.02), .17), VERDE_OSCURO, sel)
        poner(cono(q, v(0, 7.05, 0), base_h, .11, .09), HOJA, sel)
        for lado, grados, lon, fuerza in ((-1, 148, 1.72, 1.0),
                                          (1, 42, 1.8, .75)):
            ang = np.radians(grados) + pose.hojas * fuerza * (1 if lado > 0
                                                              else .8)
            # En coordenadas de la hoja: x a lo largo, y a lo ancho.
            r = girar_z(q - base_h, v(0, 0, 0), -ang)
            s = np.clip(r[:, 0] / lon, 0, 1)
            ancho = .43 * np.maximum(np.sin(np.pi * s ** 1.2), 0) ** .9 + .035
            curva = .1 * np.sin(np.pi * s) * lado
            cx = np.clip(r[:, 0], 0, lon)
            dx = r[:, 0] - cx
            lateral = np.abs(r[:, 1] - curva) - ancho
            fondo = np.abs(r[:, 2]) - (.09 - .04 * s)
            hoja = (np.hypot(np.maximum(lateral, 0), dx) + np.minimum(
                np.maximum(lateral, fondo), 0) + np.maximum(fondo, 0)) * .7 - .04
            poner(hoja, HOJA, sel)
            nervio = np.maximum.reduce(
                [np.abs(r[:, 1] - curva) - .025, -r[:, 0],
                 r[:, 0] - lon * .82, fondo - .045])
            poner(nervio, HOJA_CLARA, sel)

    # Canasta colgada de la mano, con sus verduras.
    cx, cz = -2.36, .95
    corre = pose.mano_i - MANO_I
    sel = zona(v(cx, 1.1, cz) + corre, 1.7)
    if len(sel):
        q = girar_z(p[sel] - corre, MANO_I, -pose.canasta * .5)
        radial = np.hypot(q[:, 0] - cx, q[:, 2] - cz)
        radio = .58 + .2 * np.clip((q[:, 1] - .4) / .8, 0, 1)
        ang = np.arctan2(q[:, 2] - cz, q[:, 0] - cx)
        trenza = .032 * np.sin(ang * 16 + np.floor(q[:, 1] * 6) * np.pi) \
            * np.abs(np.sin(q[:, 1] * 6 * np.pi))
        vaso = np.maximum.reduce(
            [(radial - radio - trenza) * .8, q[:, 1] - 1.16, .44 - q[:, 1]])
        poner(vaso - .07, MIMBRE, sel)
        poner(aro(q, v(cx, 1.2, cz), .8, .1), MIMBRE, sel)
        x, y = q[:, 0] - cx - .05, q[:, 1] - 1.2
        asa = np.hypot(np.hypot(x, y) - .78, q[:, 2] - cz) - .085
        poner(np.maximum(asa, -y), MIMBRE, sel)
        poner(cono(q, v(cx - .38, 1.1, cz), v(cx - .6, 1.86, cz - .05),
                   .25, .13), MAIZ, sel)
        for dx, a in ((-.74, 2.15), (-.28, 1.3), (.42, .8)):
            c = v(cx + dx, 1.42, cz - .15)
            poner(elipsoide(girar_z(q, c, -a), c, v(.4, .12, .1)),
                  VERDURA, sel)
        poner(esfera(q, v(cx + .02, 1.3, cz + .2), .32), TOMATE, sel)
        poner(cono(q, v(cx + .34, 1.1, cz), v(cx + .56, 1.68, cz), .2, .08),
              ZANAHORIA, sel)
        poner(esfera(q, v(cx - .02, 1.52, cz - .22), .3), VERDURA, sel)
    return d, m


# ---------------------------------------------------------------- render
def letrero():
    im = Image.new('L', (400, 140), 0)
    fuente = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 112)
    ImageDraw.Draw(im).text((200, 70), 'Surca', 255, font=fuente, anchor='mm')
    return np.asarray(im, dtype=F) / 255


def colores(p, m, pose):
    c = COLOR[m].copy()
    _, p = cuerpo_local(p, pose)
    h = cabeza_local(p, pose)
    x, y = h[:, 0], h[:, 1]
    # Mejillas.
    piel = (m == PIEL) & (h[:, 2] > .7)
    for lado in (-1, 1):
        r = np.hypot((x - lado * 1.17) / .42, (y - 4.38) / .3)
        w = ((1 - paso(.3, 1.15, r)) * piel)[:, None] * .8
        c = c * (1 - w) + rgb('F0A091') * w
    # El nombre en el chaleco.
    texto = letrero()
    tu = (p[:, 0] - .24) / .92 * 399
    tv = (2.86 - p[:, 1]) / .34 * 139
    sel = np.nonzero((m == CHALECO) & (p[:, 2] > 0) & (tu >= 0) & (tu <= 399)
                     & (tv >= 0) & (tv <= 139))[0]
    w = texto[tv[sel].astype(int), tu[sel].astype(int)][:, None]
    c[sel] = c[sel] * (1 - w) + rgb('F6EFDC') * w
    # La plastilina nunca es de un solo tono.
    c *= (1 + .05 * ruido(h, 1.6))[:, None]
    maiz = np.nonzero(m == MAIZ)[0]
    grano = np.abs(np.sin(p[maiz, 0] * 26) * np.sin(p[maiz, 1] * 22))
    c[maiz] *= (.78 + .3 * grano ** .4)[:, None]
    mimbre = np.nonzero(m == MIMBRE)[0]
    hilo = np.sin(p[mimbre, 0] * 17 + np.floor(p[mimbre, 1] * 6) * np.pi)
    c[mimbre] *= (.88 + .17 * hilo)[:, None]
    return c


def dibujar(t, muestras=2):
    pose = Pose(t)
    W, H = ANCHO * muestras, ALTO * muestras
    # Cámara lejana, de frente y apenas desde arriba.
    ojo = v(0, 6.2, 40)
    mira = v(-.05, 4.38, 0)
    adelante = mira - ojo
    adelante /= np.linalg.norm(adelante)
    derecha = np.cross(adelante, v(0, 1, 0))
    derecha /= np.linalg.norm(derecha)
    arriba = np.cross(derecha, adelante)
    alto_vista = 9.9
    dist = np.linalg.norm(mira - ojo)
    xs = ((np.arange(W, dtype=F) + .5) / W - .5) * alto_vista * W / H
    ys = (.5 - (np.arange(H, dtype=F) + .5) / H) * alto_vista
    gx, gy = np.meshgrid(xs, ys)
    rd = (adelante * dist + gx.reshape(-1, 1) * derecha
          + gy.reshape(-1, 1) * arriba).astype(F)
    rd /= largo(rd)[:, None]

    total = np.full(W * H, 33, dtype=F)
    toca = np.zeros(W * H, dtype=bool)
    vivos = np.arange(W * H)
    for _ in range(130):
        d = escena(ojo + rd[vivos] * total[vivos, None], pose)[0]
        total[vivos] += d * .82
        cerca = d < .004
        toca[vivos[cerca]] = True
        vivos = vivos[~cerca & (total[vivos] < 48)]
        if not len(vivos):
            break

    idx = np.nonzero(toca)[0]
    p = ojo + rd[idx] * total[idx, None]
    for _ in range(3):
        total[idx] += escena(p, pose)[0] * .8
        p = ojo + rd[idx] * total[idx, None]
    m = escena(p, pose)[1]

    e = .014
    nor = np.zeros_like(p)
    for k in (v(1, -1, -1), v(-1, -1, 1), v(-1, 1, -1), v(1, 1, 1)):
        nor += k * escena(p + k * e, pose)[0][:, None]
    nor /= np.maximum(largo(nor), 1e-6)[:, None]

    ver = -rd[idx]
    luz = v(-.45, .66, .6)
    luz /= np.linalg.norm(luz)

    # Sombra blanda.
    sombra = np.ones(len(p), dtype=F)
    s = np.full(len(p), .14, dtype=F)
    vivos = np.nonzero(nor @ luz > -.3)[0]
    for _ in range(40):
        d = escena(p[vivos] + nor[vivos] * .06 + luz * s[vivos, None], pose)[0]
        sombra[vivos] = np.minimum(sombra[vivos],
                                   np.clip(2.6 * d / s[vivos], 0, 1))
        s[vivos] += np.clip(d, .045, .4)
        vivos = vivos[(d > .002) & (s[vivos] < 7)]
        if not len(vivos):
            break
    sombra = sombra * sombra * (3 - 2 * sombra)

    # Oclusión ambiental: oscurece los rincones.
    ao = np.zeros(len(p), dtype=F)
    for i, lejos in enumerate((.07, .16, .3, .5, .75)):
        d = escena(p + nor * lejos, pose)[0]
        ao += np.maximum(lejos - d, 0) / lejos * (.7 ** i)
    ao = np.clip(1 - .32 * ao, .3, 1)

    base = colores(p, m, pose)
    nl = nor @ luz
    difusa = np.clip((nl + .45) / 1.45, 0, 1) ** 1.3 * (.4 + .6 * sombra)
    cielo = .5 + .5 * nor[:, 1]
    relleno = np.clip(nor @ v(.8, .15, .55), 0, 1)
    ambiente = (v(.31, .27, .23) * (1 - cielo)[:, None]
                + v(.50, .53, .57) * cielo[:, None]) * ao[:, None]
    color = base * (ambiente + v(.90, .82, .70) * difusa[:, None]
                    + v(.10, .12, .14) * (relleno * ao)[:, None])
    borde = 1 - np.clip(np.einsum('ij,ij->i', nor, ver), 0, 1)
    color += ((m == PIEL) * np.clip(.6 - nl, 0, 1) * ao)[:, None] \
        * v(.06, .024, .008)
    color += (borde ** 3 * .12 * ao)[:, None] * v(1.0, .93, .8) * (base + .2)
    medio = luz + ver
    medio /= largo(medio)[:, None]
    nh = np.clip(np.einsum('ij,ij->i', nor, medio), 0, 1)
    duro = np.where(m == OJO, 50.0, 11.0)
    color += (nh ** duro * BRILLOSO[m] * sombra)[:, None]
    color[m == BRILLO] = 1.0

    img = np.zeros((W * H, 4), dtype=F)
    img[idx, :3] = np.clip(color, 0, 1)
    img[idx, 3] = 1
    img = img.reshape(ALTO, muestras, ANCHO, muestras, 4).mean(axis=(1, 3))
    a = img[:, :, 3:4]
    color = (img[:, :, :3] / np.maximum(a, 1e-6)) ** (1 / 2.2)
    sal = np.concatenate([color, a], axis=2)
    return Image.fromarray((np.clip(sal, 0, 1) * 255 + .5).astype(np.uint8),
                           'RGBA')


def _cuadro(t):
    return np.asarray(dibujar(t))


if __name__ == '__main__':
    if sys.argv[1] == 'prueba':
        momentos = [float(x) for x in sys.argv[3:]] or [0.0]
        with Pool(len(momentos)) as grupo:
            cuadros = grupo.map(_cuadro, momentos)
        tira = Image.new('RGBA', (ANCHO * len(cuadros), ALTO),
                         (134, 163, 114, 255))
        for i, c in enumerate(cuadros):
            tira.alpha_composite(Image.fromarray(c, 'RGBA'), (ANCHO * i, 0))
        tira.save(sys.argv[2])
    else:
        carpeta = sys.argv[2]
        momentos = [i / FPS for i in range(int(FPS * SEGUNDOS))]
        cuadros = []
        with Pool(24) as grupo:
            for i, c in enumerate(grupo.imap(_cuadro, momentos)):
                cuadros.append(Image.fromarray(c, 'RGBA'))
                print('cuadro', i + 1, 'de', len(momentos), flush=True)
        cuadros[0].save(f'{carpeta}/mascota_quieta.webp', 'WEBP', quality=85,
                        method=6)
        cuadros[0].save(f'{carpeta}/mascota_saluda.webp', 'WEBP',
                        save_all=True, append_images=cuadros[1:],
                        duration=round(1000 / FPS), loop=0, quality=CALIDAD,
                        alpha_quality=80, method=6, minimize_size=True)
