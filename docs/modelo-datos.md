# Modelo de datos

Columnas nuevas, fórmulas del precio y qué lee y escribe cada pantalla. La estructura de las listas existentes está en [estructura-tablas.md](estructura-tablas.md).

**Reglas de diseño** (las mismas de los repos hermanos):
- Solo se **añaden** columnas, con nombre interno limpio (sin espacios ni acentos) y el visible igual.
- Los porcentajes se guardan como fracción (`0.4` = 40 %).
- Sin columnas calculadas nuevas: la app calcula y guarda el valor. La única calculada es el `Campo11` que ya existe.
- Los importes se redondean a 2 decimales y los kg a 3 al guardar (D-20).
- Las columnas las crea `scripts/02-Columnas-Laser.ps1`: primero en las copias de prueba (creadas el 09/12/2026: `TABLA LASER PRUEBA`, `PRESUPUESTOS TABLA LASER PRUEBA`, `ENTRADAS ALMACEN PRUEBA` y `horas PRUEBA`; V-F0-01 a V-F0-03 en verde) y después en las listas reales (T-13).

## Columnas nuevas en TABLA LASER

| Visible | Interno | Tipo | Uso |
|---|---|---|---|
| Fecha trabajo | `FechaTrabajo` | DateTime (solo fecha), default hoy | Fecha de los movimientos y de las horas |
| Operario | `Operario` | Lookup → PRECIOS HORAS (`NOMBRE`) | Un operario por trabajo (D-12) |
| Tipo hora | `TipoHora` | Text (20), default `n` | Se copia a `horas` |
| Artículo material | `CodigoMaterial` | Lookup → ARTICULOS ALMACEN (`CODIGO`) | Artículo de chaperos que sale del stock |
| Precio material | `PrecioMaterial` | Number (4 decimales) | €/kg aplicado (`UltimoPrecio` al guardar, o el escrito a mano si no hay, D-25) |
| Margen material | `MargenMaterial` | Number | Fracción, 0 a 0,5 |
| Corte bruto | `CorteBruto` | Currency | `LongitudCorte × Tarifa` |
| Descuento corte | `DescuentoCorte` | Number | 0 o 0,2 |
| Mínimo aplicado | `MinimoAplicado` | Boolean | Sí si se cobró el mínimo de 80 € |
| Recargo horas | `RecargoHoras` | Currency | 10 € por media hora empezada por encima de 1 h |
| Id corte | `IdCorteEA` | Number | ID de la fila del corte en ENTRADAS ALMACEN |
| Id horas | `IdHoras` | Number | ID de la fila en `horas` |

La salida de material sigue enlazada con la columna existente `ID_x0020_MATERAIL_x0020_DE_x0020` (lookup al ID de ENTRADAS ALMACEN).

Un trabajo **sin `IdCorteEA`** es de la app vieja: se consulta pero no se edita (D-21).

## Columnas nuevas en PRESUPUESTOS TABLA LASER

| Visible | Interno | Tipo | Uso |
|---|---|---|---|
| Fecha presupuesto | `FechaPresupuesto` | DateTime (solo fecha), default hoy | Fecha del PDF |
| Idioma | `Idioma` | Choice `ES`, `EN`, default `ES` | Idioma del PDF |
| Corte bruto, Descuento corte, Mínimo aplicado, Recargo horas | `CorteBruto`, `DescuentoCorte`, `MinimoAplicado`, `RecargoHoras` | Como en TABLA LASER | Desglose del precio |
| Trabajo creado | `TrabajoCreado` | Number | ID del trabajo de TABLA LASER al aceptar (D-15) |
| Enlace PDF | `EnlacePDF` | Hyperlink | Último PDF generado |

El margen, el €/kg y el artículo usan las columnas existentes `MARGEN`, `PRECIOMATERIAL` e `IDMATERIAL`.

## Permisos: ENCARGADOS TALLER

No hay lista de permisos propia (D-22). Se usa `ENCARGADOS TALLER`, la de App Taller: `Title` = correo del encargado, en minúsculas, una fila por encargado. Quien está en ella edita; el resto solo consulta. La app solo la lee; la mantiene negocio. Los correos no se copian al repositorio.

## Constantes y tablas de la app (`App.Formulas.fx`)

| Fórmula | Valor | Uso |
|---|---|---|
| `nfIdProveedorLaser` | 836 | Proveedor `LASER` |
| `nfIdStockSynergy` | 626 | Proveedor `STOCK synergy` |
| `nfJobLaser` | `"LASER"` | Job de ASTILLEROS, EXTERNO y todas las horas. Su ID (7610) se lee al arrancar |
| `nfCodigoCorte` | `"LASER"` | Artículo «MAQUINA LASER» de la fila del corte |
| `nfOperarioDefecto` | `"ANGEL M"` | Operario por defecto (D-23) |
| `nfMinimoCorte` | 80 | € |
| `nfUmbralDescuento`, `nfDescuentoLargo` | 15000, 0.2 | mm y fracción |
| `nfRecargoMediaHora` | 10 | € por media hora empezada por encima de 1 h |
| `nfMargenAstilleros`, `nfMargenDefecto`, `nfMargenMaximo` | 0.1, 0.4, 0.5 | |
| `nfPuedeEditar` | `!IsBlank(LookUp('ENCARGADOS TALLER', Title = Lower(User().Email)))` | D-22. Mismo patrón que `nfEsEncargado` de App Taller |

### Equivalencias de material (`nfMaterialesLaser`)

Relacionan el material de TABLA LASER (`field_4`) con la fila de tarifa y con el material de stock (`MATERIALES.Title`). `Preferir` ordena primero los artículos cuyo `CONCEPTO` contiene ese texto. Validadas por negocio (D-24).

| Material láser | Tarifa | Material de stock | Preferir |
|---|---|---|---|
| INOX | OTROS | Inox | |
| INOX PULIDO | OTROS | Inox | `PULID` |
| ALUMINIO 5083 | OTROS | Alu | `5083` |
| ALUMINIO 6083 | OTROS | Alu | `6082` |
| HIERRO | OTROS | Hierro | |
| ACERO NAVAL | ACERO NAVAL | Naval "A" | |
| BRONCE | OTROS | — (no hay chapa de bronce en chaperos) | |
| DUPLEX | OTROS | Duplex | |
| LATON | OTROS | Latón | |

## Fórmulas

Variables: `mm` = longitud de corte, `e` = grosor, `h` = tiempo (horas), `m` = fila de `nfMaterialesLaser`.

**Tarifa** (RN-1). `colTarifas` se carga al arrancar (51 filas):

```text
tarifaFila = First(SortByColumns(Filter(colTarifas, Title = m.Tarifa, field_1 >= e), "field_1", SortOrder.Ascending))
Tarifa     = tarifaFila.field_2
Aviso      = tarifaFila.field_1 <> e      // grosor superior al pedido
SinTarifa  = IsBlank(tarifaFila)          // más de 25 mm: no deja guardar
```

**Corte** (RN-2, D-7):

```text
CorteBruto     = mm × Tarifa
DescuentoCorte = If(mm > 15000, 0.2, 0)
CorteNeto      = CorteBruto × (1 − DescuentoCorte)
MinimoAplicado = CorteNeto < 80
RecargoHoras   = If(h > 1, 10 × RoundUp((h − 1) / 0.5, 0), 0)
ImporteCorte   = Round(Max(CorteNeto, 80) + RecargoHoras, 2)     → Campo10
```

**Material** (RN-3), solo si `field_10` = `SI`:

```text
Peso            = Round(Largo × Ancho × e × PesoEspecifico / 1000000 × Unidades, 3)   → field_13 (solo lectura, D-28)
PrecioMaterial  = Coalesce(articulo.UltimoPrecio, €/kg escrito por el operario)        (D-25: sin precio, no guarda)
ImporteMaterial = Round(Peso × PrecioMaterial × (1 + Margen), 2)                       → Campo1
```

`PesoEspecifico` sale de `MATERIALES` por el `Material` del artículo elegido, como en `scrStock` de la app de stock.

**Total** = `Campo10 + Campo1 + extras` (columna calculada `Campo11`).

### Comprobación con trabajos reales

| Trabajo | Datos | Fórmula | SharePoint |
|---|---|---|---|
| 606 | INOX 12 mm, 11.584,03 mm, 1 h | 11.584,03 × 0,027 = 312,77 | 312,76881 |
| 612 | ACERO NAVAL 5 mm, 7.467 mm, 1 h | 7.467 × 0,025 = 186,68 | 186,675 |
| 618 | INOX PULIDO 2 mm, 12.886,39 mm; 11,52 kg × 6,12 × 1,1 | 180,41 + 77,55 = 257,96 | 257,9621 |

## Artículos de chaperos (RN-4, D-8)

```text
Filter(colChaperos, Material.Value = m.Stock, Medida1 = e)   ordenado: primero los que contienen m.Preferir, después por StockActual descendente
```

`colChaperos` se carga al arrancar con `Filter('ARTICULOS ALMACEN', Campo1 = "chaperos")` (149 filas, delegable) y se queda con los de `MEDIDA` `kg`/`kgs`. Con un resultado se elige solo; con varios el operario elige en una galería que muestra código, concepto, stock y último precio; sin resultados avisa.

## Qué lee y escribe cada pantalla

| Pantalla | Lee | Escribe |
|---|---|---|
| `scrTrabajos` | TABLA LASER (los últimos 2.000, ordenados por ID; filtros delegables por `Title`, `field_4` y `Campo12`) | — |
| `scrTrabajo` | TABLA LASER, `colTarifas`, `colChaperos`, MATERIALES, PROYECTOS (`ESTADO0 = "ABIERTO"`), operarios (`colTrabajadores`, D-12) | TABLA LASER, ENTRADAS ALMACEN, `horas`, adjuntos |
| `scrPresupuestos` | PRESUPUESTOS TABLA LASER | — |
| `scrPresupuesto` | PRESUPUESTOS TABLA LASER, `colTarifas`, `colChaperos`, MATERIALES | PRESUPUESTOS TABLA LASER; flujo `LaserPDF` |

### Guardar un trabajo (`scrTrabajo`)

Cada paso es **idempotente**: si el ID enlazado está vacío se crea la fila; si no, se actualiza la misma. Si un paso falla, la app avisa y **volver a guardar** completa lo que falte sin duplicar.

1. `Patch('TABLA LASER', …)` con los datos y los importes → `varTrabajo` (ya tiene `ID`).
2. **Corte** → ENTRADAS ALMACEN: `FECHA`, `CODIGO` (LASER), `PROVEEDOR` (836), `ALBARAN` = `Text(varTrabajo.ID)`, `CANTIDAD` 1, `CANTIDADSALIDA` 1, `PRECIO` = `Campo10`, `DESCUENTO` 0, `Campo1` 0, `PROYECTO` (Job), `TRABAJADOR`, `EXTRADESCRIPCION`. Se crea o se actualiza con `IdCorteEA`.
3. **Material** → si `field_10` = `SI`: salida con `CODIGO` (artículo), `PROVEEDOR` (626), `ALBARAN`, `CANTIDADSALIDA` = peso, `PRECIO` = `PrecioMaterial`, `Campo1` = margen, `PROYECTO`, `TRABAJADOR`. Se crea o se actualiza con `ID_x0020_MATERAIL_x0020_DE_x0020`. Si es `NO` y existía, se borra (D-13).
4. **Horas** → `horas`: `FECHA`, `HORAS`, `TIPO_x0020_HORA`, `NOMBRE`, `DOSSIER` (LASER), `DESCRIPCI_x00d3_N` = ID. Se crea o se actualiza con `IdHoras`. Las horas se patchean con `{Id, Value}`, como los lookups de ENTRADAS ALMACEN en la app de stock; Studio puede pedir el nombre visible `'JOB NUMBER'` en lugar de `DOSSIER` (T-12).
5. `Patch('TABLA LASER', varTrabajo, {IdCorteEA, ID_x0020_MATERAIL_x0020_DE_x0020, IdHoras})`.

Los Patch de ENTRADAS ALMACEN copian los de `APP CONTROL STOCK/app/scrEntrada.pa.yaml` (entrada = salida, con `ALBARAN`) y `scrSalida.pa.yaml` (salida de STOCK synergy).

### Borrar un trabajo (RN-12)

`Remove` de las filas `IdCorteEA`, material e `IdHoras`, y después del trabajo. Solo encargados, sin `FACTURADO` y tras confirmar.

## Rendimiento y delegación

- TABLA LASER (606) y PRESUPUESTOS TABLA LASER caben en el límite de 2.000; aun así las galerías filtran en el servidor (`Title`, `field_4`, `Campo12` y fecha son delegables) para cuando crezcan.
- ENTRADAS ALMACEN y `horas` se escriben y se buscan **por ID** (`LookUp(…, ID = x)` es delegable), nunca por `ALBARAN` ni por `DOSSIER` (este no está indexado).
- ARTICULOS ALMACEN (más de 4.500) no se carga entera: solo los chaperos.
- PROYECTOS: `Filter(PROYECTOS, ESTADO0 = "ABIERTO")`, con búsqueda por `Job_x0020_` y `QW`.
