# CLAUDE.md

## Qué es este proyecto

**App Laser**: app de Power Apps (canvas) para la máquina de corte láser de Synergy Nox, que se vende con la marca **Laser Cut Mallorca (LCM)**. Sustituye a la app láser anterior.

- El **operario** registra cada corte: tipo de cliente, material, grosor, milímetros de corte y tiempo. La app calcula el precio con `TABLA PRECIOS CORTE LASER`.
- Al guardar, el trabajo queda en `TABLA LASER` y se generan los movimientos:
  - el **corte**, como servicio del proveedor `LASER`, en `ENTRADAS ALMACEN`;
  - el **material** de stock, como salida de `STOCK synergy`, en `ENTRADAS ALMACEN`;
  - las **horas** del operario, en `horas`.
- El PDF que genera la máquina se adjunta al trabajo.
- La app hace **presupuestos** (`PRESUPUESTOS TABLA LASER`) en PDF, en español o en inglés. Un presupuesto aceptado se convierte en un trabajo.

**Stack:** SharePoint Online (sitio `https://synergynoxcom.sharepoint.com/sites/CONTROLTRABAJOSTALLER`), Power Apps canvas y Power Automate. Solo **conectores estándar** de Microsoft 365: no hay licencias Premium.

**Listas:**
- `TABLA LASER` y `PRESUPUESTOS TABLA LASER` (lectura y escritura; ya existen, solo se añaden columnas).
- `TABLA PRECIOS CORTE LASER` (solo lectura: tarifas €/mm).
- `ENTRADAS ALMACEN` y `horas` (escritura de filas nuevas; las comparten App Taller y App Control Stock).
- `ARTICULOS ALMACEN`, `MATERIALES`, `PROYECTOS`, `PROVEEDORES` y `PRECIOS HORAS` (solo lectura).
- `ENCARGADOS TALLER` (solo lectura; la de App Taller): permisos de edición (D-22).

**Repos hermanos** (en `C:\Users\arman\proyectos\`): `APP CONTROL STOCK` (salidas de stock, operarios, kg ↔ medida), `prueba-presupuesto` (presupuestos y PDF con OneDrive) y `APP TALLER`. Reutiliza sus patrones antes de inventar uno nuevo.

## Documentación

| Documento | Para qué sirve |
|---|---|
| [docs/requisitos.md](docs/requisitos.md) | Casos de uso, reglas y criterios de aceptación. **Empieza por aquí** |
| [docs/modelo-datos.md](docs/modelo-datos.md) | Columnas nuevas, fórmulas del precio y qué lee y escribe cada pantalla |
| [docs/flujos.md](docs/flujos.md) | Procesos (corte, edición, presupuesto → trabajo), estados y navegación |
| [docs/formato-pdf.md](docs/formato-pdf.md) | PDF del presupuesto (ES/EN) con la imagen de LCM |
| [docs/tareas.md](docs/tareas.md) | **Lista única de tareas pendientes**. Ver [Mantenimiento de tareas](#mantenimiento-de-tareas) |
| [docs/plan-lanzamiento.md](docs/plan-lanzamiento.md) | Fases, criterios de salida y riesgos |
| [docs/verificacion.md](docs/verificacion.md) | Pruebas por fase. Si cambia una regla, actualiza sus pruebas |
| [docs/decisiones.md](docs/decisiones.md) | Decisiones tomadas y puntos abiertos |
| [docs/estructura-tablas.md](docs/estructura-tablas.md) | Estructura de las listas, con sus nombres internos |
| [app/](app/README.md) | Código de la app: fórmulas y pantallas en YAML para pegar en Studio |
| [scripts/](scripts/README.md) | Scripts PnP.PowerShell (consultas y cambios en SharePoint) |
| [pdf/](pdf/flujo-LaserPDF.md) | Guía del flujo que genera el PDF del presupuesto |

## Reglas del proyecto

- **Usa siempre el nombre interno** de las columnas de SharePoint, nunca el visible. Casi ninguno coincide: en TABLA LASER, IMPORTE MATERIAL es `Campo1`, IMPORTE CORTE es `Campo10`, TOTAL es `Campo11` y el tipo de cliente va en `Title`. En ENTRADAS ALMACEN, MARGEN es `Campo1` y JOB NUMBER es `PROYECTO`. En ARTICULOS ALMACEN, LUGAR es `Campo1` y GRUPO es `LUGAR`. En `horas`, JOB NUMBER es `DOSSIER`. Consulta [estructura-tablas.md](docs/estructura-tablas.md).
- En Power Automate, los nombres internos que empiezan por `_` llevan delante `OData_`.
- **ENTRADAS ALMACEN y horas las comparten otras apps.** No cambies ni borres columnas: solo se añaden filas. En TABLA LASER y PRESUPUESTOS TABLA LASER solo se **añaden** columnas: los 606 trabajos antiguos se mantienen.
- **No copies datos de `PRECIOS HORAS`** (DNI, salarios, teléfonos, coste por hora) a la documentación ni a código de ejemplo. De esa lista solo se usan `NOMBRE`, `PARTES TRABAJO` y `BAJA`.
- Los correos de `ENCARGADOS TALLER` no se suben al repositorio.
- Los CSV de `archivos/` son exportaciones locales y **no se suben**. Sí se suben las imágenes de marca de `archivos/imagenes/`.
- Los CSV exportados usan formato **es-ES** (`52.300,00 €`, `40,00%`).
- Documentación, comentarios y nombres de negocio **en español**.
- No propongas conectores Premium (Dataverse, SQL, HTTP, AI Builder, plantilla de Word…) sin avisar de que requieren licencia.
- Los cambios de esquema se prueban primero en una copia de prueba. Los scripts simulan si no se les pasa `-Confirmar`.
- **Imagen corporativa:** la de Laser Cut Mallorca, no la turquesa de Synergy. Colores y logos en [formato-pdf.md](docs/formato-pdf.md#imagen-de-laser-cut-mallorca).

## Mantenimiento de tareas

[docs/tareas.md](docs/tareas.md) es la **única** lista de pendientes.

- **Pendiente nuevo:** añádelo en el mismo cambio a `tareas.md`, con un ID nuevo (`T-xx`, el siguiente libre), responsable y dependencias. Deja la referencia `(T-xx)` en el documento de origen. No crees casillas `- [ ]` en otros documentos.
- **Tema resuelto:** bórralo de `tareas.md` junto con sus referencias `(T-xx)`. Si era una decisión, regístrala con fecha en [decisiones.md](docs/decisiones.md). Actualiza los documentos afectados, las dependencias y los contadores.
- **Al empezar una sesión**, revisa `tareas.md` por si algo ya se resolvió.
- Los IDs **no se reutilizan**.

## Glosario

| Término | Significado |
|---|---|
| **Trabajo** | Fila de `TABLA LASER`: un corte de un plano, con su material, tiempo e importes. Su `ID` es el albarán de sus movimientos |
| **Tipo de cliente** | `INTERNO` (proyecto propio, Job abierto), `ASTILLEROS` (cliente principal, único) o `EXTERNO` (pequeño cliente sin proyecto propio). Se guarda en `Title` |
| **Job LASER** | Proyecto `LASER` de PROYECTOS. Recibe el corte y el material de ASTILLEROS y EXTERNO, y **todas** las horas de la láser |
| **Proveedor LASER** | Proveedor con el que el corte entra como servicio en ENTRADAS ALMACEN (artículo `LASER`, «MAQUINA LASER») |
| **Tarifa** | €/mm de corte lineal, por material (`ACERO NAVAL` u `OTROS`) y grosor, en `TABLA PRECIOS CORTE LASER` |
| **Chaperos** | Artículos de `ARTICULOS ALMACEN` con LUGAR (`Campo1`) = `chaperos`: las planchas, en kg, que usa la máquina |
| **STOCK synergy** | Proveedor de las salidas del stock propio |
| **Material Synergy** | `SI` si la chapa sale de nuestro stock; `NO` si la trae el cliente (solo se cobra el corte) |

## Reglas de negocio clave

- **Corte** = `LongitudCorte (mm) × Tarifa`. La longitud es la total del plano: no se multiplica por las unidades.
  1. Más de 15.000 mm: **−20 %** sobre todo el corte.
  2. Si queda por debajo de **80 €**, se cobra 80 €.
  3. Más de 1 h de operario: **+10 €** por cada media hora empezada por encima de la primera hora.
- **Tarifa:** `ACERO NAVAL` usa su fila; el resto de materiales, `OTROS`. Grosor sin fila: el superior más cercano, con aviso.
- **Material** (solo si es de Synergy) = `Peso (kg) × UltimoPrecio × (1 + Margen)`. Margen: 10 % fijo para ASTILLEROS; 40 % por defecto para INTERNO y EXTERNO, editable de 0 % a 50 %.
- **Extras** (pintado…): importe total, solo suma al trabajo. No crea movimientos.
- **Total** = Corte + Material + Extras. Sin IVA.
- **Destino:** INTERNO → Job abierto elegido. ASTILLEROS y EXTERNO → Job `LASER`. Las horas, siempre a `LASER`.
- El corte entra en ENTRADAS ALMACEN **sin margen**: la tarifa ya incluye el beneficio.
- **Horas:** un operario por trabajo (por defecto ANGEL M), tipo de hora `n` editable.
- **Permisos:** quien está en `ENCARGADOS TALLER` registra, corrige y presupuesta; el resto solo consulta e imprime (D-22).
- Artículo **sin `UltimoPrecio`**: la app pide el €/kg a mano, con aviso (D-25).
