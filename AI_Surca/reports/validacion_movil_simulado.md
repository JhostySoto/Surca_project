# Validación por tiempo móvil (pedidos simulados)

> Datos simulados: no son pedidos reales.
> Mide qué tan estable es el método, no la precisión con compradores reales.

### Estimar 1 semana(s) adelante (6 vueltas de 8 semanas)

| Método | MAE promedio | ± entre vueltas | RMSE promedio | Cambio vs. base | Vueltas que gana a la base |
|---|---:|---:|---:|---:|---:|
| Última semana | 12.95 | 0.21 | 18.36 | +23.9 % | 0 de 6 |
| Promedio de semanas anteriores (línea base) | 10.45 | 0.39 | 14.79 | +0.0 % | 0 de 6 |
| Regresión lineal (Ridge) | 9.74 | 0.34 | 13.97 | -6.8 % | 6 de 6 |
| Bosque aleatorio | 9.77 | 0.34 | 14.01 | -6.6 % | 6 de 6 |
| Gradient boosting | 9.75 | 0.34 | 13.99 | -6.7 % | 6 de 6 |

### Estimar 2 semana(s) adelante (6 vueltas de 8 semanas)

| Método | MAE promedio | ± entre vueltas | RMSE promedio | Cambio vs. base | Vueltas que gana a la base |
|---|---:|---:|---:|---:|---:|
| Última semana | 13.10 | 0.48 | 18.63 | +23.8 % | 0 de 6 |
| Promedio de semanas anteriores (línea base) | 10.58 | 0.44 | 14.99 | +0.0 % | 0 de 6 |
| Regresión lineal (Ridge) | 9.77 | 0.34 | 14.01 | -7.7 % | 6 de 6 |
| Bosque aleatorio | 9.79 | 0.35 | 14.06 | -7.5 % | 6 de 6 |
| Gradient boosting | 9.77 | 0.35 | 14.03 | -7.6 % | 6 de 6 |
