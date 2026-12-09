# Resultados con pedidos simulados

> Datos simulados: no son pedidos reales.
> Sirven para probar el proceso. No miden la precisión con compradores reales.

### Estimar 1 semana(s) adelante (3213 filas de prueba)

| Método | MAE | RMSE | Error % |
|---|---:|---:|---:|
| Última semana | 13.1 | 18.7 | 67.1 |
| Promedio de semanas anteriores (línea base) | 10.6 | 15.0 | 56.8 |
| Regresión lineal (Ridge) | 9.9 | 14.4 | 52.3 |
| Bosque aleatorio | 9.9 | 14.4 | 52.3 |
| Gradient boosting | 9.9 | 14.4 | 52.3 |

Modelo elegido con la validación: **Regresión lineal (Ridge)**.

### Estimar 2 semana(s) adelante (3213 filas de prueba)

| Método | MAE | RMSE | Error % |
|---|---:|---:|---:|
| Última semana | 13.4 | 19.2 | 67.4 |
| Promedio de semanas anteriores (línea base) | 10.8 | 15.2 | 57.7 |
| Regresión lineal (Ridge) | 9.9 | 14.4 | 52.4 |
| Bosque aleatorio | 9.9 | 14.5 | 52.2 |
| Gradient boosting | 9.9 | 14.5 | 52.5 |

Modelo elegido con la validación: **Regresión lineal (Ridge)**.
