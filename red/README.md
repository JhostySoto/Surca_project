# Red de la cooperativa Surca (diseño simulado)

Archivo: `surca_cooperativa.pkt` (Cisco Packet Tracer). Es una **propuesta**: la API real usa Supabase, en la nube.

## Direccionamiento

| VLAN | Nombre | Red | Puerta | Equipos |
|---|---|---|---|---|
| 10 | ADMINISTRACION | 192.168.10.0/24 | .1 | PC-ADMIN (DHCP) |
| 20 | PRODUCTORES | 192.168.20.0/24 | .1 | AP y teléfonos (DHCP) |
| 30 | SERVIDORES | 192.168.30.0/24 | .1 | SRV-API .10 |
| 35 | BASE_DATOS | 192.168.35.0/24 | .1 | SRV-BD .10 |
| 40 | GESTION | 192.168.40.0/24 | .1 | SRV-GESTION .10, SW1 .2, SW2 .3 |
| 50 | INVITADOS | 192.168.50.0/24 | .1 | PC-INVITADO (DHCP) |
| - | Internet | 200.0.0.0/30 | .1 | SRV-INTERNET .2 |

## Cables

| Desde | Hasta |
|---|---|
| R1 G0/0 (troncal) | SW1 G0/1 |
| R1 G0/1 | SRV-INTERNET |
| SW1 G0/2 (troncal) | SW2 G0/2 |
| SW1 F0/1, F0/2, F0/3 | SRV-API, SRV-BD, SRV-GESTION |
| SW2 F0/1, F0/2, F0/3 | PC-ADMIN, AP-PRODUCTORES, PC-INVITADO |

## ACL (en R1)

| ACL | Dónde | Regla |
|---|---|---|
| PRODUCTORES | G0/0.20 entrada | Solo HTTPS a la API; no entran al resto de la red interna; sí a Internet |
| INVITADOS | G0/0.50 entrada | No entran a la red interna; sí a Internet |
| BASE_DATOS | G0/0.35 salida | Solo la API, al puerto 5432 (y ping para probar) |
| GESTION | G0/0.40 salida | Solo Administración; syslog desde la red interna |
| 10 | líneas VTY | SSH solo desde Administración |
| DESDE-INTERNET | G0/1 entrada | Desde fuera solo entra HTTPS a la API, y las respuestas a lo que se pide desde dentro |

## NAT (en R1)

| Tipo | Regla |
|---|---|
| Sobrecarga (PAT) | La red interna (192.168.0.0/16) sale a Internet con 200.0.0.1 |
| Estático | 200.0.0.1:443 lleva a SRV-API 192.168.30.10:443 |

Desde Internet, la API se abre en `https://200.0.0.1`.

## Pruebas hechas

| Prueba | Resultado esperado y obtenido |
|---|---|
| PRODUCTOR1 abre `https://192.168.30.10` | Abre la página |
| PRODUCTOR1 hace ping a la API | Bloqueado |
| PC-INVITADO hace ping a la API | Bloqueado |
| PC-INVITADO hace ping a Internet | Responde |
| PC-ADMIN hace ping a la base de datos | Bloqueado |
| SRV-API hace ping a la base de datos | Responde |
| SRV-INTERNET abre `https://200.0.0.1` | Abre la página de la API |
| SRV-INTERNET abre `http://200.0.0.1` | Bloqueado |
| SRV-INTERNET hace ping a 200.0.0.1, PC-ADMIN o la API | Bloqueado |
| PC-INVITADO abre `http://200.0.0.2` | Abre la página |
| SSH de PC-ADMIN a SW1 | Entra |
| Syslog en SRV-GESTION | Recibe mensajes de R1, SW1 y SW2 |

## Claves del laboratorio (solo para la simulación)

No son claves reales ni deben usarse en ningún equipo o cuenta real.

| Uso | Valor |
|---|---|
| Usuario local de respaldo | `respaldo` / `SurcaLab-Respaldo1` |
| Enable | `SurcaLab-Enable1` |
| Clave RADIUS | `SurcaLab-Radius1` |
| Comunidad SNMP de solo lectura | `SurcaLab-Lectura` |

## AAA (se llena a mano en Packet Tracer)

En SRV-GESTION: Services > AAA.

1. Service: **On**.
2. Network Configuration: Client Name `R1`, Client IP `192.168.40.1`, Secret `SurcaLab-Radius1`, ServerType `Radius`. Pulse **Add**.
3. User Setup: usuario `admin` y la clave de laboratorio que usted elija. Pulse **Add**.
4. Guarde el archivo (Ctrl+S).

Prueba: en PC-ADMIN, Command Prompt, `ssh -l admin 192.168.10.1`.

El usuario `respaldo` del router solo sirve si el servidor AAA no responde.

## Limitaciones

- El switch 2960 de Packet Tracer no admite `aaa new-model`: los switches usan el usuario local. El AAA está en R1.
- SNMP se consulta a mano desde PC-ADMIN: Desktop > MIB Browser.
- El punto de acceso está sin contraseña (SSID `Default`): Packet Tracer no permite configurar el cliente por esta vía.
