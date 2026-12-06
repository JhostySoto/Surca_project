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

## Limpieza y revisión de los datos

El archivo ya viene limpio del cuaderno de Minería de Datos (`Surca_EDA_Preprocesamiento.ipynb`). Aquí **no se limpió nada más**. Solo se revisó:
- 536 filas, sin valores vacíos y sin semanas repetidas por familia.
- Todas las semanas están seguidas (siete días entre una y otra) en las tres familias.
- 5 semanas marcadas como atípicas (0.9 %): 3 en `train` y 2 en `test`. El cuaderno las dejó marcadas con `atipico` y con el valor limitado, por eso se repite 7726.625 en lácteos.

Sensibilidad: sin contar esas 5 semanas ni en el entrenamiento ni en el error, los errores bajan un poco y la conclusión no cambia (la línea base pasa de 260.8 a 237.8 con gradient boosting a 1 semana, y de 269.4 a 246.5 con regresión lineal a 2 semanas).
