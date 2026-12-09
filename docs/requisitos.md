# Requisitos: App Laser

Especificación funcional de la app de la máquina láser. El detalle técnico está en [modelo-datos.md](modelo-datos.md), [flujos.md](flujos.md) y [formato-pdf.md](formato-pdf.md).

## 1. Objetivo

Synergy corta chapa con una máquina láser TRUMPF y vende el servicio con la marca **Laser Cut Mallorca**. Cada corte parte de un plano 2D; la máquina gasta energía y gas según el material y el grosor, y por eso el precio es una **tarifa por milímetro de corte lineal** según material y grosor.

Hoy los cortes se registran con una app antigua que hay que **rehacer**. La nueva app tiene que:

1. Registrar cada corte en `TABLA LASER` y calcular su precio.
2. Llevar el **corte** a `ENTRADAS ALMACEN` como servicio del proveedor `LASER`, con albarán = ID del trabajo y sin margen (la tarifa ya incluye el beneficio).
3. Si el material sale de nuestro stock, darle **salida** en `ENTRADAS ALMACEN` (proveedor `STOCK synergy`) con su margen.
4. Registrar las **horas** del operario en `horas`.
5. Guardar el **PDF que genera la máquina** como adjunto del trabajo.
6. Hacer **presupuestos** con PDF en español o inglés, con la imagen de LCM, y llevar su control (pendiente, aceptado, cancelado).

## 2. Usuarios

| Usuario | Qué hace |
|---|---|
| **Encargados** (operario de la láser, administración) | Registran y corrigen cortes, adjuntan el PDF de la máquina y hacen presupuestos. La facturación sigue fuera de la app |
| **Resto de usuarios** | Ven trabajos y presupuestos, abren adjuntos e imprimen PDF |

Los encargados son los de la lista `ENCARGADOS TALLER`, la misma de App Taller (D-22).

## 3. Alcance

**Dentro:**
- App canvas para registrar trabajos, adjuntar el PDF de la máquina y hacer presupuestos.
- Escritura en `TABLA LASER`, `PRESUPUESTOS TABLA LASER`, `ENTRADAS ALMACEN` y `horas`.
- Flujo `LaserPDF` para el PDF del presupuesto (HTML → PDF con OneDrive, estándar).
- Columnas nuevas en las dos listas láser.

**Fuera (por ahora):**
- Facturación: `FACTURADO` y `FACTURA` los sigue llevando administración.
- Más de un corte o más de un operario por trabajo o presupuesto.
- Recalcular los trabajos antiguos o corregir los PDF de la app vieja.
- IVA (los importes son sin IVA).
- Conectores Premium.

## 4. Datos que introduce el operario

**Trabajo** (`TABLA LASER`):
- Tipo de cliente: INTERNO, ASTILLEROS o EXTERNO.
- Job (solo INTERNO): entre los proyectos `ABIERTO`.
- Cliente o barco (texto; para EXTERNO es el nombre del cliente).
- Nombre del pedido, responsable, operación, descripción y calidad de corte (por defecto `BUENO`).
- Material (INOX, INOX PULIDO, ALUMINIO 5083, ALUMINIO 6083, HIERRO, ACERO NAVAL, BRONCE, DUPLEX, LATON) y grosor (mm).
- Material Synergy (SI/NO). Si es SI: artículo de chaperos, largo, ancho y unidades. La app calcula el peso (no se puede cambiar).
- Margen del material (solo INTERNO y EXTERNO).
- Longitud de corte (mm), del programa de la máquina.
- Operario (por defecto ANGEL M, D-23), tiempo (horas, admite decimales: 1,5 = 1 h 30 min), tipo de hora (por defecto `n`) y fecha.
- Extras: importe total de trabajos excepcionales (pintado…).
- PDF de la máquina (uno o varios adjuntos).

**Presupuesto** (`PRESUPUESTOS TABLA LASER`): los mismos datos del corte y el material, sin operario, más el idioma del PDF (ES/EN).

## 5. Reglas de negocio

- **RN-1. Tarifa.** Se busca en `TABLA PRECIOS CORTE LASER` por material de tarifa y grosor:
  - `ACERO NAVAL` → fila `ACERO NAVAL`; cualquier otro material → fila `OTROS` (D-6).
  - Si no hay fila de ese grosor, se usa la del **grosor superior más cercano** y la app lo avisa (ej. INOX 2,5 mm → OTROS 3 mm). Si no hay ninguno superior (más de 25 mm), no deja guardar.
  - La tarifa aplicada se guarda en el trabajo (`TARIFA`), para que un cambio de tarifas no altere los trabajos hechos.
- **RN-2. Importe del corte** (D-7):
  1. `CorteBruto = LongitudCorte × Tarifa`. La longitud es la total del plano, sin multiplicar por las unidades (D-5).
  2. Si `LongitudCorte > 15.000 mm`: `× 0,80`.
  3. Si el resultado es menor de 80 €: **80 €**.
  4. Recargo: `10 € × RoundUp((Tiempo − 1) / 0,5)` si `Tiempo > 1 h`; si no, 0.
  5. `ImporteCorte = paso 3 + recargo`.
- **RN-3. Importe del material** (solo si Material Synergy = SI):
  - `Peso = Largo × Ancho × Grosor × PesoEspecífico / 1.000.000 × Unidades` (mm y g/cm³ → kg). Lo calcula la app y no se puede cambiar (D-28).
  - `ImporteMaterial = Peso × UltimoPrecio × (1 + Margen)`. `UltimoPrecio` es el último precio de compra del artículo en `ARTICULOS ALMACEN` (D-9). Si está vacío, el operario escribe el €/kg; la app avisa y no deja guardar sin él (D-25).
  - Margen: ASTILLEROS 10 % fijo; INTERNO y EXTERNO 40 % por defecto, editable de 0 % a 50 %.
- **RN-4. Artículo.** El material sale de un artículo de **chaperos** (`Campo1` = `chaperos`). La app filtra por el material de stock equivalente y por grosor (`Medida1`); si hay más de uno, el operario elige (se ve stock y último precio); si hay uno, se elige solo; si no hay ninguno, avisa y no deja guardar con Material Synergy = SI (D-8). Las equivalencias entre el material de la láser y el de stock están validadas (D-24); BRONCE no tiene chapa en stock.
- **RN-5. Extras.** Importe total; solo suma al trabajo. No crea movimientos (D-10).
- **RN-6. Total.** `Total = ImporteCorte + ImporteMaterial + Extras`, sin IVA. Lo calcula la columna `Campo11` de SharePoint.
- **RN-7. Destino de los movimientos** (D-11):
  - INTERNO: corte y material al Job elegido, que tiene que estar `ABIERTO`.
  - ASTILLEROS y EXTERNO: corte y material al Job `LASER`.
  - Horas: **siempre** al Job `LASER`.
- **RN-8. Corte en ENTRADAS ALMACEN.** Una fila de compra directa: artículo `LASER`, proveedor `LASER`, `ALBARAN` = ID del trabajo, entrada = salida = 1, `PRECIO` = ImporteCorte, margen 0. No altera el stock.
- **RN-9. Material en ENTRADAS ALMACEN.** Una fila de salida: artículo elegido, proveedor `STOCK synergy`, `ALBARAN` = ID del trabajo, `CANTIDADSALIDA` = Peso (kg), `PRECIO` = €/kg aplicado (UltimoPrecio o el escrito a mano), `Campo1` = Margen, `TRABAJADOR` = operario.
- **RN-10. Horas.** Una fila: fecha, operario, `HORAS` = Tiempo, tipo de hora (por defecto `n`), Job `LASER`, descripción = ID del trabajo. Un solo operario por trabajo. El operario se elige entre los activos (`PARTES TRABAJO` y sin `BAJA`), por defecto ANGEL M (D-12).
- **RN-11. Edición.** Un trabajo guardado se puede corregir mientras no esté `FACTURADO`. Al guardar, la app actualiza sus filas enlazadas (corte, material y horas) en lugar de crear otras. Si se pasa Material Synergy de SI a NO, borra la salida de material; de NO a SI, la crea (D-13).
- **RN-12. Borrar.** Solo encargados y sin `FACTURADO`. Borra el trabajo y sus filas enlazadas, tras confirmar.
- **RN-13. Presupuesto.** Un corte por presupuesto, calculado con RN-1 a RN-6. Número = `ID` de la lista (continúa desde los existentes). Estados: PENDIENTE → ACEPTADO o CANCELADO (D-14).
- **RN-14. Aceptar un presupuesto.** Abre un trabajo nuevo con sus datos copiados; al guardarlo, el presupuesto pasa a ACEPTADO y queda enlazado (`PRESUPUESTO` en el trabajo, `TrabajoCreado` en el presupuesto). Un presupuesto ACEPTADO o CANCELADO no se edita y no se puede aceptar dos veces.
- **RN-15. Permisos.** Usuarios de `ENCARGADOS TALLER`: todo. Resto: consulta, abre adjuntos e imprime PDF (D-22).

## 6. Casos de uso

| Nº | Caso de uso | Resultado |
|---|---|---|
| CU-1 | Registrar un corte | Trabajo nuevo en TABLA LASER con sus importes, corte y material en ENTRADAS ALMACEN y horas en `horas` |
| CU-2 | Adjuntar el PDF de la máquina | PDF como adjunto del trabajo |
| CU-3 | Buscar y consultar trabajos | Lista filtrable por fecha, tipo de cliente, cliente, Job, material y facturado |
| CU-4 | Corregir o borrar un trabajo | Trabajo y filas enlazadas al día, sin duplicados |
| CU-5 | Hacer un presupuesto | Presupuesto PENDIENTE con su importe |
| CU-6 | Imprimir el presupuesto | PDF ES/EN con la imagen de LCM |
| CU-7 | Aceptar o cancelar un presupuesto | ACEPTADO (con su trabajo) o CANCELADO, y bloqueado |

## 7. Criterios de aceptación

Tarifas de `TABLA PRECIOS CORTE LASER` del 09/12/2026. Los casos CA-5 y CA-6 reproducen el trabajo real 618.

| Caso | Datos | Resultado esperado |
|---|---|---|
| **CA-1** Mínimo | ACERO NAVAL 5 mm, 2.000 mm, 0,5 h | 2.000 × 0,025 = 50,00 → corte **80,00 €** |
| **CA-2** Descuento | INOX 3 mm (OTROS 0,015), 20.000 mm, 1 h | 300,00 × 0,80 = **240,00 €** |
| **CA-3** Recargo | INOX 12 mm (OTROS 0,027), 11.584,03 mm, 1,75 h | 312,77 + 2 × 10 = **332,77 €** |
| **CA-4** Grosor sin fila | INOX 2,5 mm | Tarifa de OTROS 3 mm (0,015) y aviso |
| **CA-5** Astilleros | INOX PULIDO 2 mm, 12.886,39 mm, 1 h, artículo 4007, 11,52 kg, UltimoPrecio 6,12 | Corte 12.886,39 × 0,014 = **180,41 €**; material 11,52 × 6,12 × 1,10 = **77,55 €**; total **257,96 €** |
| **CA-6** Interno | CA-5 como INTERNO, Job abierto, margen 40 % | Material 11,52 × 6,12 × 1,40 = **98,70 €**; total **279,11 €** |
| **CA-7** Movimientos | Guardar CA-5 (ID = n) | ENTRADAS ALMACEN: corte (LASER, proveedor LASER, albarán n, 1/1, 180,41, margen 0, Job LASER) y material (4007, STOCK synergy, albarán n, salida 11,52, 6,12, margen 0,10, Job LASER). `horas`: 1 h, `n`, ANGEL M, Job LASER, descripción n |
| **CA-8** Sin material | CA-5 con Material Synergy = NO | Sin fila de material; IMPORTE MATERIAL 0; total 180,41 € |
| **CA-9** Extras | CA-8 + extras 25 € | Total 205,41 €; ninguna fila nueva por los extras |
| **CA-10** Job | INTERNO | Solo se ofrecen Jobs `ABIERTO`; el corte y el material van a ese Job y las horas a LASER |
| **CA-11** Edición | Cambiar en CA-7 el tiempo a 2 h | Corte 200,41 €; se actualizan las mismas filas de corte y horas, sin crear otras |
| **CA-12** Margen | INTERNO con margen 60 % | No deja guardar (máximo 50 %) |
| **CA-13** Permisos | Usuario que no está en `ENCARGADOS TALLER` | Ve trabajos y presupuestos; no ve los botones de guardar, borrar ni aceptar |
| **CA-14** Presupuesto | Aceptar un presupuesto PENDIENTE y guardar el trabajo | Trabajo con `PRESUPUESTO` = nº; presupuesto ACEPTADO; no se puede aceptar otra vez |
