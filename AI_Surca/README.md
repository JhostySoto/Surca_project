# AI_Surca

Modelo de estimación de demanda de Surca. Un script que corre una vez al día: lee los pedidos de PostgreSQL y guarda en la tabla `estimaciones` cuánto se espera vender de cada producto en las próximas 2 semanas.

**Tecnologías:** Python · pandas · scikit-learn · PostgreSQL (SQLAlchemy + psycopg2)

> Los datos de entrenamiento son **simulados**. No son pedidos reales.

## Cómo correrlo

```bash
python -m venv .venv
.venv\Scripts\activate          # en Windows
pip install -r requirements.txt
cp .env.example .env
pytest
```

## Estructura

```
src/surca_ai/
  constantes.py     semanas a estimar y aviso de datos simulados
tests/              pruebas con pytest
data/               datos simulados generados (no se suben a git)
```

## Plan

1. Generar datos simulados de pedidos (estacionalidad, ruido).
2. Entrenar una regresión con scikit-learn.
3. Evaluar con MAE y RMSE contra una línea base: el promedio de semanas anteriores.
4. Escribir las estimaciones en la tabla `estimaciones` de la base de datos del backend.

## Resultados con datos públicos (1 de diciembre de 2026)

Mientras no existan pedidos de Surca, el modelo se prueba con el conjunto de datos limpio del proyecto (ventas semanales de tres familias de productos, de Kaggle). **No son pedidos de Surca.** El archivo va en `data/processed/dataset_limpio_proyecto.csv` y no se sube a Git.

```bash
python -m surca_ai.evaluar     # escribe reports/resultados_modelo.md y .json
pytest
```

Cómo se evalúa:
- Se estima 1 y 2 semanas hacia adelante usando solo ventas ya ocurridas. No se usan petróleo ni transacciones, porque no se saben de antemano.
- Se entrena con la partición `train` y se mide una sola vez en `test` (110 filas), separadas por tiempo.
- El modelo se elige con el último 20 % del entrenamiento, sin mirar la prueba.
- La línea base es el promedio de las semanas anteriores.

Resultado, en MAE sobre la prueba:

| Horizonte | Línea base | Modelo elegido | Cambio |
|---|---:|---:|---:|
| 1 semana | 280.5 | 254.0 (Gradient boosting) | -9.5 % |
| 2 semanas | 286.8 | 261.9 (Regresión lineal) | -8.7 % |

Limitaciones: la prueba es pequeña (110 filas, solo 23 de PRODUCE), la mejora no es igual en todas las familias y no se hizo ninguna prueba estadística. Son datos de otro negocio, así que sirven para comparar métodos, no para prometer cifras a los productores.

## Siguiente: modelo preentrenado

Comparar con un modelo de series de tiempo preentrenado (por ejemplo Chronos-2) usando **la misma partición y las mismas métricas**, para decidir con números si vale la pena cambiar.

## Validación por tiempo móvil con pedidos simulados (15 de diciembre de 2026)

> **Todo es simulado.** Mide qué tan estable es el método, no la precisión con compradores reales.

Una sola partición de prueba depende de la suerte de esas semanas. Aquí se repite 6 veces: en cada vuelta se entrena solo con lo anterior a una fecha de corte y se prueba con las 8 semanas siguientes, avanzando en el tiempo.

```bash
PYTHONUTF8=1 PYTHONPATH=src python -m surca_ai.validacion_movil   # escribe reports/validacion_movil_simulado.md y .json
```

Resultado, MAE promedio de las 6 vueltas (kilos por semana, producto y lugar):

| Horizonte | Línea base | Mejor modelo | Cambio | Vueltas que gana |
|---|---:|---:|---:|---:|
| 1 semana | 10.45 | 9.74 (Regresión lineal) | -6.8 % | 6 de 6 |
| 2 semanas | 10.58 | 9.77 (Regresión lineal) | -7.7 % | 6 de 6 |

Qué dice y qué no:
- Los tres modelos le ganan a la línea base en las 6 vueltas, y la diferencia entre vueltas (±0.3 a 0.4) es menor que la mejora (0.7 a 0.8). La mejora es estable.
- Los tres modelos quedan casi iguales entre sí. Probamos usar 2, 4, 8 y 13 semanas de historia y el error no baja de unos 9.7. Con datos simulados el límite lo pone el ruido que inventó el simulador, no el modelo. Por eso no se agregó más complejidad.
- No dice nada sobre compradores reales. Para eso hacen falta pedidos reales de la app o ventas reales de unos pocos productores.

## Limpieza y revisión de los datos

El archivo ya viene limpio del cuaderno de Minería de Datos (`Surca_EDA_Preprocesamiento.ipynb`). Aquí **no se limpió nada más**. Solo se revisó:
- 536 filas, sin valores vacíos y sin semanas repetidas por familia.
- Todas las semanas están seguidas (siete días entre una y otra) en las tres familias.
- 5 semanas marcadas como atípicas (0.9 %): 3 en `train` y 2 en `test`. El cuaderno las dejó marcadas con `atipico` y con el valor limitado, por eso se repite 7726.625 en lácteos.

Sensibilidad: sin contar esas 5 semanas ni en el entrenamiento ni en el error, los errores bajan un poco y la conclusión no cambia (la línea base pasa de 260.8 a 237.8 con gradient boosting a 1 semana, y de 269.4 a 246.5 con regresión lineal a 2 semanas).

## Pedidos simulados de varios lugares (3 de diciembre de 2026)

> **Todo es simulado.** Cantidades, pedidos, compradores, productores y temporadas son inventados.

Lugares: Loja, Cuenca, Machala, Guayaquil, Quito, Ambato, Riobamba, Ibarra y Portoviejo. Son 17 productos durante 104 semanas.

### Fuentes combinadas

No se pegan filas de distintos archivos: de cada fuente se toma solo una forma.

| Fuente | Qué aporta |
|---|---|
| Reportes del MAG 2011-2022 (dos archivos) | Precio base (últimos 24 meses) y cambio por mes (sin la tendencia de los años) |
| Tabla de cultivos de Loja 2025 (INEC, ESPAC) | Qué productos agregar |
| Datos públicos de Kaggle, familia PRODUCE | Meses fuertes y flojos, y efecto de los feriados |
| Supuestos propios | Cantidades, pedidos, personas, elasticidad de precio (-0,3) y recargo |

Mejora de MAE frente a la línea base, promedio de 3 semillas (datos simulados):

| Caso | 1 semana | 2 semanas |
|---|---:|---:|
| 9 productos, precios 2021-2022 | 7,2 % | 8,3 % |
| 9 productos, precios 2011-2022 | 7,0 % | 7,7 % |
| 17 productos, precios 2011-2022 | 6,6 % | 7,4 % |

Los precios nuevos **no mejoran el modelo**: las diferencias están dentro de lo que cambia al variar la semilla. El modelo no ve los precios; solo dan forma a la simulación. Los MAE en kilos de casos con distintos productos no se comparan entre sí.

El precio de referencia es la mediana de los últimos 24 meses de los reportes mayoristas del MAG, con un recargo supuesto de 40 %. Como el reporte no tiene Loja, para Loja se usan Azuay y El Oro.

```powershell
$env:PYTHONPATH="src"
python -m surca_ai.data.simular ruta/al/mag_2021agosto.csv ruta/al/mag_2022mayo.csv
python -m surca_ai.evaluar_simulado
```

Salidas: `data/raw/pedidos_simulados.csv` (no se sube a Git), `reports/resultados_simulado.md` y `reports/estimaciones_simuladas.csv`.

Los errores medidos aquí solo prueban que el proceso funciona: el modelo aprende patrones que pusimos nosotros.

## Probar la IA (para la app)

> **Datos simulados.**

```powershell
$env:PYTHONPATH="src"
python -m surca_ai.prueba_app
```

Escribe `Frontend_Surca/lib/data/prueba_ia_simulada.dart`, que usa el apartado «Probar la IA» del panel. Hay que volver a compilar la app.

## Lo que más se consume (para la app)

> **Datos simulados.**

```powershell
$env:PYTHONPATH="src"
python -m surca_ai.evaluar_simulado
python -m surca_ai.tendencias
```

El segundo comando escribe `Frontend_Surca/lib/data/consumo_loja_simulado.dart`: los productos de Loja ordenados por lo que se estima en 2 semanas. La app se actualiza al volver a compilarla; no usa la base.

## Guardar las estimaciones en la base

> **El modelo se entrena con datos simulados.** Las cifras son de referencia.

Necesita el cambio `012_ia_nombres.sql` del backend, los pedidos simulados (`surca_ai.data.simular`) y `DATABASE_URL` en `.env` con la cuenta `surca_ia`.

```powershell
pip install -r requirements.txt
$env:PYTHONPATH="src"
python -m surca_ai.estimar --ver
python -m surca_ai.estimar
```

`--ver` solo muestra; sin él, guarda. Se corre una vez al día. Cada producto publicado usa sus propios pedidos confirmados o entregados si lleva 8 semanas vendiendo; si no, la serie simulada de Loja del mismo nombre, convertida a su unidad (kg, libra, arroba o quintal) y repartida entre quienes lo publican. Con otro nombre o unidad no se estima.

En Windows la ejecuta cada día la tarea programada `Surca - estimacion de demanda` (12:00), con `estimar_diario.ps1`. El resultado queda en `registro_estimaciones.log`. Cada persona crea la tarea en su computadora.
