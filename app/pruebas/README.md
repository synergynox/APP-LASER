# Pantallas de prueba

Pantallas para comprobar en Studio cosas que no se pueden probar desde PnP. No forman parte de la app: se pegan en una app de prueba (o en la App Laser antes de construirla) y se borran después.

## scrPruebaEscritura (T-12, V-F0-04)

Comprueba que Power Apps escribe con los lookups que usará la app. **Solo escribe en las copias de prueba**: `horas PRUEBA` y `ENTRADAS ALMACEN PRUEBA`.

1. App de lienzo en blanco, formato **Tableta** (puede ser la propia `App Laser`).
2. **Datos:** SharePoint > CONTROLTRABAJOSTALLER > `horas PRUEBA`, `ENTRADAS ALMACEN PRUEBA`, `PRECIOS HORAS`, `PROYECTOS` y `ARTICULOS ALMACEN`.
3. Copia [scrPruebaEscritura.pa.yaml](scrPruebaEscritura.pa.yaml) y pégalo en la vista de árbol (clic derecho > **Pegar**).
4. Abre la pantalla (vista previa). La línea de abajo debe mostrar `Operario: ANGEL M (ID …) · Job: LASER (ID 7610)`.
5. Pulsa los botones por orden y anota lo que sale:

| Botón | Qué hace | Resultado esperado |
|---|---|---|
| 1 | Fila en `horas PRUEBA`: 1,5 h, tipo `n`, ANGEL M, Job LASER | `OK horas: ID … · NOMBRE ANGEL M · JOB LASER · HORAS 1,5` |
| 2 | Fila de corte en `ENTRADAS ALMACEN PRUEBA` (artículo LASER, proveedor LASER, 1/1, 180,41 €) | `OK corte: ID … · LASER · LASER · 180,41 €` |
| 3 | Salida de material (artículo 4007, STOCK synergy, 11,52 kg, margen 10 %) | `OK material: ID … · 4007 · 11,52 kg · margen 0,1` |
| 4 | Actualiza la fila de horas del botón 1 a 2 h | `OK actualizada: ID (el mismo) · HORAS 2 · filas en horas PRUEBA: 1` |

**Si sale un ERROR** en el botón 1 por `DOSSIER` o `NOMBRE`: cambia en la fórmula `DOSSIER:` por `'JOB NUMBER':` (el nombre visible) y vuelve a probar. Anota qué forma funciona: es la que usará `scrTrabajo` (T-23).

6. Comprueba las filas en SharePoint (listas `horas PRUEBA` y `ENTRADAS ALMACEN PRUEBA`) y bórralas, o deja que las borre desarrollo.
