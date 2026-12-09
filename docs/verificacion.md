# Verificación

Catálogo de pruebas de la App Laser. Si cambia una regla, actualiza sus pruebas. Los datos de los criterios CA-x están en [requisitos.md](requisitos.md#7-criterios-de-aceptación).

**Tipos:** M = manual en la app · S = script o consulta PnP.

## Fase 0 · Preparación (V-F0)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-F0-01 | `01-Esquema-Laser.ps1` en las copias de prueba | S | Están todas las columnas nuevas de [modelo-datos.md](modelo-datos.md), con su tipo y default |
| V-F0-02 | `02-Columnas-Laser.ps1` sin `-Confirmar` | S | Solo muestra lo que haría; no cambia nada |
| V-F0-03 | `02-Columnas-Laser.ps1` dos veces seguidas | S | La segunda no crea nada (lo que existe no se toca) |
| V-F0-04 | Botones 1 a 4 de `scrPruebaEscritura` | M | Fila de horas con fecha, horas, tipo, `NOMBRE` y `DOSSIER` correctos; fila de corte y de material con sus lookups; el botón 4 cambia la misma fila (T-12) |
| V-F0-05 | Un encargado (en `ENCARGADOS TALLER`) y un usuario que no lo es | M | `nfPuedeEditar` da verdadero y falso |

## Cálculo (V-CAL)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-CAL-01 | CA-1 (mínimo) | M | Corte 80,00 €, `MinimoAplicado` = Sí |
| V-CAL-02 | CA-2 (descuento) | M | Corte 240,00 €, `DescuentoCorte` = 0,2 |
| V-CAL-03 | Justo 15.000 mm | M | Sin descuento (solo por encima) |
| V-CAL-04 | CA-3 (recargo, 1,75 h) | M | Recargo 20 €, corte 332,77 € |
| V-CAL-05 | Tiempo 1 h y 1,5 h | M | Recargo 0 € y 10 € |
| V-CAL-06 | CA-4 (INOX 2,5 mm) | M | Tarifa de 3 mm y aviso |
| V-CAL-07 | Grosor 30 mm | M | Sin tarifa: no deja guardar |
| V-CAL-08 | ACERO NAVAL contra INOX del mismo grosor | M | Usan las filas ACERO NAVAL y OTROS |
| V-CAL-09 | CA-5 (Astilleros) | M | Corte 180,41; material 77,55; total 257,96; margen fijo 10 %, no editable |
| V-CAL-10 | CA-6 (Interno, 40 %) | M | Material 98,70; total 279,11 |
| V-CAL-11 | CA-12 (margen 60 %) y margen −5 % | M | No deja guardar |
| V-CAL-12 | Peso: 200 × 200 × 2 mm, inox, 1 ud | M | 0,640 kg; la casilla no se puede editar (D-28) |
| V-CAL-13 | CA-9 (extras) | M | El total suma los extras |
| V-CAL-14 | Material + grosor con varios artículos (INOX 2 mm) | M | Galería para elegir; con INOX PULIDO salen primero los «PULIDA» |
| V-CAL-15 | Material + grosor con un solo artículo | M | Se elige solo |
| V-CAL-16 | BRONCE con Material Synergy = SI | M | Aviso «no hay chapa en stock» y no deja guardar con SI |
| V-CAL-17 | Artículo sin `UltimoPrecio` | M | Pide el €/kg con aviso; sin él no deja guardar; con él, el importe y la salida usan ese precio (D-25) |

## Movimientos (V-MOV)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-MOV-01 | CA-7: guardar un trabajo de Astilleros con material | M + S | 1 fila de corte y 1 de material en ENTRADAS ALMACEN PRUEBA y 1 en `horas PRUEBA`, con los valores de CA-7; los tres ID guardados en el trabajo |
| V-MOV-02 | CA-10: trabajo INTERNO | M + S | Corte y material en el Job interno; horas en LASER |
| V-MOV-03 | CA-8: sin material | S | Sin fila de material |
| V-MOV-04 | Selector de Job | M | Solo ofrece Jobs `ABIERTO` |
| V-MOV-05 | Cortar la conexión tras guardar el trabajo y volver a guardar | M + S | Se completan las filas que faltan, sin duplicados |
| V-MOV-06 | Importes en ENTRADAS ALMACEN | S | Corte con margen 0; `PRECIO` = `Campo10` redondeado a 2 decimales |
| V-MOV-07 | Operario por defecto | M | ANGEL M; la lista solo tiene operarios activos y solo muestra `NOMBRE` |

## Edición y borrado (V-EDI)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-EDI-01 | CA-11: cambiar el tiempo a 2 h | M + S | Corte 200,41 €; mismas filas actualizadas |
| V-EDI-02 | Pasar Material Synergy de SI a NO y de NO a SI | M + S | Se borra la salida de material y después se crea una nueva |
| V-EDI-03 | Abrir un trabajo de la app vieja (sin `IdCorteEA`) | M | Solo lectura (D-21) |
| V-EDI-04 | Abrir un trabajo `FACTURADO` | M | Solo lectura |
| V-EDI-05 | Borrar un trabajo | M + S | Desaparecen el trabajo, su corte, su material y sus horas |

## Permisos (V-PER)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-PER-01 | CA-13: usuario que no es encargado | M | Ve todo; no ve Guardar, Borrar, Nuevo, Aceptar ni Cancelar |
| V-PER-02 | Encargado | M | Ve y usa todos los botones |

## Adjuntos (V-ADJ)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-ADJ-01 | Adjuntar un PDF de la máquina | M | Queda en el trabajo; la lista muestra el clip |
| V-ADJ-02 | Adjuntar dos PDF y quitar uno | M | Queda uno |
| V-ADJ-03 | Usuario que no es encargado | M | Puede abrir el adjunto, no añadir ni quitar |

## Presupuestos (V-PRE)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-PRE-01 | Nuevo presupuesto | M | Estado PENDIENTE, nº = ID siguiente al último (73 o más) |
| V-PRE-02 | Mismos datos que CA-5 | M | Mismos importes que el trabajo |
| V-PRE-03 | CA-14: aceptar y guardar el trabajo | M + S | Trabajo con `PRESUPUESTO` = nº; presupuesto ACEPTADO con `TrabajoCreado` |
| V-PRE-04 | Aceptar y salir sin guardar | M | Presupuesto sigue PENDIENTE |
| V-PRE-05 | Abrir un ACEPTADO o un CANCELADO | M | Solo lectura; sin botón Aceptar |
| V-PRE-06 | Cancelar | M | CANCELADO; no crea trabajo |

## PDF (V-PDF)

| ID | Prueba | Tipo | Resultado esperado |
|---|---|---|---|
| V-PDF-01 | PDF en ES de CA-5 | M | Campos del PDF viejo, total 257,96 € (no ×10), logo y colores LCM |
| V-PDF-02 | El mismo en EN | M | Textos en inglés y formato `€257.96` |
| V-PDF-03 | Sin Material Synergy y sin extras | M | No salen peso, material ni extras |
| V-PDF-04 | Corte con mínimo | M | Importe corte 80,00 €; no se ve «mínimo» ni la tarifa |
| V-PDF-05 | Vínculo | M | Se abre en otra pestaña y queda en `EnlacePDF` |

## Prueba de humo (antes del piloto)

1. Un encargado abre la app: carga la lista sin errores.
2. Registra CA-5 en las listas de prueba y comprueba sus tres movimientos.
3. Adjunta un PDF.
4. Hace un presupuesto, imprime el PDF en ES y en EN y lo acepta.
5. Un usuario que no es encargado abre lo mismo y no puede cambiar nada.
