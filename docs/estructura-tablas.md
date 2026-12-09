# Estructura de las listas

Listas de SharePoint que usa la App Laser, con sus **nombres internos**. Leídas con PnP el 09/12/2026. Las listas compartidas (ENTRADAS ALMACEN, horas, PROYECTOS, ARTICULOS ALMACEN…) están documentadas con más detalle en `APP CONTROL STOCK/docs/estructura-tablas.md` y `APP TALLER/docs/estructura-tablas.md`; aquí solo va lo que usa esta app.

Las columnas nuevas se describen en [modelo-datos.md](modelo-datos.md).

- [TABLA LASER](#tabla-laser)
- [PRESUPUESTOS TABLA LASER](#presupuestos-tabla-laser)
- [TABLA PRECIOS CORTE LASER](#tabla-precios-corte-laser)
- [ENTRADAS ALMACEN](#entradas-almacen)
- [horas](#horas)
- [ARTICULOS ALMACEN y MATERIALES](#articulos-almacen-y-materiales)
- [PROYECTOS, PROVEEDORES, PRECIOS HORAS y ENCARGADOS TALLER](#proyectos-proveedores-precios-horas-y-encargados-taller)

---

## TABLA LASER

Trabajos de corte. **606 elementos** (IDs hasta el 618). Adjuntos activados (ningún trabajo antiguo tiene adjuntos).

| Columna (visible) | Nombre interno | Tipo | Default | Notas |
|---|---|---|---|---|
| ID | `ID` | Contador | | Albarán de los movimientos del trabajo |
| CLIENTE | `Title` | Text | | **Tipo de cliente**: `INTERNO` 353, `ASTILLEROS`/`astilleros` 253. La app escribe también `EXTERNO` (D-18) |
| BARCO | `field_1` | Note | | Barco o nombre del cliente |
| DESCRIPCIÓN | `field_2` | Note | | |
| UNIDADES | `field_3` | Number | | Piezas |
| MATERIAL | `field_4` | Choice | | `INOX`, `INOX PULIDO`, `ALUMINIO 5083`, `ALUMINIO 6083`, `HIERRO`, `ACERO NAVAL`, `BRONCE`, `DUPLEX`, `LATON` |
| ESPESOR | `field_5` | Number | | mm |
| CALIDAD DE CORTE | `field_6` | Note | | `BUENO` en el presupuesto |
| NOMBRE DEL PEDIDO | `field_7` | Note | | |
| OPERACIÓN | `field_8` | Number | | Nº de operación del cliente |
| RESPONSABLE | `field_9` | Note | | Persona que encarga (ej. el jefe de proyecto) |
| MATERIAL SYNERGY | `field_10` | Choice | | `SI` / `NO` |
| LARGO | `field_11` | Number | | mm |
| ANCHO | `field_12` | Number | | mm |
| PESO | `field_13` | Number | | kg (total, de todas las unidades) |
| LONGITUD CORTE | `field_14` | Number | | mm, total del plano |
| TIEMPO OPERARIO | `field_15` | Number | | Horas (0,5 · 1 · 1,5…) |
| IMPORTE MATERIAL | `Campo1` | Currency | | |
| IMPORTE CORTE | `Campo10` | Currency | | |
| EXTRAS TRABAJOS | `extras` | Currency | | |
| TOTAL IMPORTE | `Campo11` | Calculada (Currency) | | `=[IMPORTE CORTE]+[IMPORTE MATERIAL]+[EXTRAS TRABAJOS]` |
| FACTURADO | `Campo12` | Boolean | `0` | Lo marca administración |
| FACTURA | `Campo13` | Text | | Lo rellena administración |
| JOB NUMER | `JOB_x0020_NUMER` | Lookup → PROYECTOS (`Job_x0020_`) | | `LASER` en 259 trabajos |
| TARIFA | `TARIFA` | Number | `0.04` | €/mm aplicado |
| ID MATERIAL DE STOCK | `ID_x0020_MATERAIL_x0020_DE_x0020` | Lookup → ENTRADAS ALMACEN (`ID`) | | Fila de la salida de material. 559 trabajos la tienen |
| (proyectados) | `ID_x0020_MATERAIL_x0020_DE_x00200` / `…00201` / `…00202` | Lookup proyectado | | `PRECIO`, `CANTIDADSALIDA` y `Campo1` (margen) de esa fila |
| PRESUPUESTO | `PRESUPUESTO` | Number | | ID del presupuesto de origen (3 trabajos lo tienen) |

### Lo que hace la app actual (comprobado con los trabajos 606, 612 y 618)

- `Campo10` = `field_14 × TARIFA` (sin multiplicar por unidades).
- `Campo1` = `field_13 × PRECIO × (1 + margen)`, con el `UltimoPrecio` del artículo.
- Por cada trabajo crea en ENTRADAS ALMACEN una fila de corte (artículo `LASER`, proveedor `LASER`, `ALBARAN` = ID, 1/1, `PRECIO` = `Campo10`, margen 0) y, si hay material, una salida (proveedor `STOCK synergy`, `ALBARAN` = ID, kg, margen 0,1 o 0,4).
- Por cada trabajo crea una fila en `horas` en el Job `LASER`, tipo `N`, operario ANGEL M, descripción = ID (685 filas en LASER).

---

## PRESUPUESTOS TABLA LASER

Presupuestos de corte. **24 elementos** (IDs del 49 al 72). Adjuntos activados. Mismas columnas que TABLA LASER (salvo `FACTURADO`, `FACTURA`, `JOB NUMER`, `PRESUPUESTO` y los lookups a ENTRADAS ALMACEN), más:

| Columna (visible) | Nombre interno | Tipo | Default | Notas |
|---|---|---|---|---|
| ID | `ID` | Contador | | **Número del presupuesto** (D-14) |
| CALIDAD DE CORTE | `field_6` | Note | `BUENO` | |
| MATERIAL SYNERGY | `field_10` | Choice | `NO` | |
| ESTADO | `ESTADO` | Choice (obligatoria) | `PENDIENTE` | `PENDIENTE`, `ACEPTADO`, `CANCELADO` |
| MARGEN | `MARGEN` | Number | | Fracción (0,4 = 40 %) |
| PRECIO MATERIAL | `PRECIOMATERIAL` | Number | | €/kg usado |
| ID MATERIAL | `IDMATERIAL` | Number | | ID del artículo en ARTICULOS ALMACEN |
| TOTAL IMPORTE | `Campo11` | Calculada (Currency) | | Misma fórmula que en TABLA LASER |

---

## TABLA PRECIOS CORTE LASER

Tarifas €/mm. **51 elementos**. Solo lectura.

| Columna (visible) | Nombre interno | Tipo | Notas |
|---|---|---|---|
| MATERIAL TARIFA | `Title` | Text | `ACERO NAVAL` u `OTROS` |
| ESPESOR TARIFA | `field_1` | Number | mm. ACERO NAVAL: 1 a 25. OTROS: 1, 1,5 y 2 a 25 |
| TARIFA | `field_2` | Number | €/mm. Ej.: ACERO NAVAL 5 mm = 0,025; OTROS 3 mm = 0,015; OTROS 12 mm = 0,027 |

---

## ENTRADAS ALMACEN

Movimientos de almacén (más de 36.000). **La comparten App Taller y App Control Stock:** solo se crean, actualizan o borran filas de la app láser (las de su albarán), nunca columnas.

| Columna (visible) | Nombre interno | Tipo | Uso en la App Laser |
|---|---|---|---|
| FECHA | `FECHA` | DateTime (obligatoria) | Fecha del trabajo |
| CODIGO | `CODIGO` | Lookup → ARTICULOS ALMACEN (`CODIGO`) | `LASER` en el corte; el artículo de chaperos en el material |
| PROVEEDOR | `PROVEEDOR` | Lookup → PROVEEDORES (obligatoria) | `LASER` (ID 836) en el corte; `STOCK synergy` (ID 626) en el material |
| ALBARAN | `ALBARAN` | Text (indexada) | ID del trabajo |
| CANTIDAD ENTRADA | `CANTIDAD` | Number | 1 en el corte |
| CANTIDAD SALIDA | `CANTIDADSALIDA` | Number | 1 en el corte; kg en el material |
| PRECIO | `PRECIO` | Number (obligatoria) | Importe del corte; `UltimoPrecio` en el material |
| DESCUENTO | `DESCUENTO` | Number (%) | 0 |
| MARGEN | `Campo1` | Number (%) | 0 en el corte; margen en el material |
| JOB NUMBER | `PROYECTO` | Lookup → PROYECTOS (`Job_x0020_`) | Job del trabajo o `LASER` |
| TRABAJADOR | `TRABAJADOR` | Lookup → PRECIOS HORAS (`NOMBRE`) | Operario |
| EXTRA DESCRIPCION | `EXTRADESCRIPCION` | Text | `LASER <ID> · <material> <grosor> mm` |

---

## horas

Partes de horas (más de 56.000). Solo se crean, actualizan o borran las filas de la app láser.

| Columna (visible) | Nombre interno | Tipo | Uso en la App Laser |
|---|---|---|---|
| FECHA | `FECHA` | DateTime (solo fecha) | Fecha del trabajo |
| HORAS | `HORAS` | Number | Tiempo del operario |
| TIPO HORA | `TIPO_x0020_HORA` | Text | `n` por defecto (la app vieja escribía `N`). Valores: `n`, `extra`, `AE`, `SE`, `CF` |
| NOMBRE | `NOMBRE` | Lookup → PRECIOS HORAS (`NOMBRE`) | Operario |
| JOB NUMBER | `DOSSIER` | Lookup → PROYECTOS (`Job_x0020_`), **no indexada** | Siempre `LASER` (D-11) |
| DESCRIPCIÓN | `DESCRIPCI_x00d3_N` | Note | ID del trabajo |

Ninguna app de los repos escribe todavía en `horas`: el Patch se prueba primero en una copia (T-12).

---

## ARTICULOS ALMACEN y MATERIALES

Solo lectura. LUGAR es `Campo1` y GRUPO es `LUGAR` (cruzados).

| Columna | Nombre interno | Uso |
|---|---|---|
| CODIGO, CONCEPTO | `CODIGO`, `CONCEPTO` | Selector de artículo |
| LUGAR | `Campo1` | Filtro `chaperos` |
| MEDIDA | `MEDIDA` | Solo `kg`/`kgs` (D-8) |
| Material | `Material` (lookup → MATERIALES) | Filtro por material |
| Espesor | `Medida1` | Filtro por grosor |
| Stock actual | `StockActual` | Se muestra (puede ser negativo) |
| Último precio | `UltimoPrecio` | €/kg del material (D-9) |

**Chaperos (09/12/2026): 149 artículos.** Por material: Alu 39 · Hierro 35 · Inox 34 · Naval "A" 21 · Latón 9 · Duplex 4 · Cobre 2 · Plomo 1 · Titanio 1 · sin material 3. **No hay bronce.** 63 no tienen `UltimoPrecio` (la app pide el €/kg, D-25). 84 en `kg`, 62 en `kgs`, 3 en `pcs`/`unidad`.

**MATERIALES:** `Title` y `PesoEspecifico` (g/cm³). Inox 8 · Alu 2,7 · Hierro 7,874 · Naval "A" 7,85 · Latón 8,46 · Duplex 7,8 · Bronce B12 8,8…

---

## PROYECTOS, PROVEEDORES, PRECIOS HORAS y ENCARGADOS TALLER

Solo lectura.

- **PROYECTOS:** `Job_x0020_` (Text 7, único), `QW` (cliente o barco), `Descripci_x00f3_n`, `ESTADO0` (`ABIERTO`…). El Job **`LASER`** existe (ID 7610).
- **PROVEEDORES:** `NOMBRE_x0020_O_x0020_RAZ_x00d3_N`. **`LASER`** es el ID 836; `STOCK synergy`, el 626.
- **PRECIOS HORAS:** solo `NOMBRE`, `PARTES_x0020_TRABAJO` y `BAJA` (filtro de operarios activos). No se copian otros datos.
- **ENCARGADOS TALLER** (de App Taller): `Title` = correo del encargado, en minúsculas. Quien está en ella edita en la App Laser (D-22). Los correos no se copian al repositorio.
