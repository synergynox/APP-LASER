# App Laser (Power Apps)

Código de la app de lienzo **App Laser**. Formato tableta (pantalla ancha), para el PC junto a la máquina. Solo controles clásicos. Las pantallas se construyen por fases ([plan-lanzamiento.md](../docs/plan-lanzamiento.md)). **Hecho:** nada todavía.

| Fichero | Qué es | Fase | Tarea |
|---|---|---|---|
| `App.Formulas.fx` / `App.Formulas.es.fx` | Fórmulas con nombre: colores LCM, permisos (`nfPuedeEditar`, con `ENCARGADOS TALLER`, D-22), constantes (proveedores, Job y artículo LASER, mínimo, descuento, recargo, márgenes), `nfMaterialesLaser` y, en la fase 4, `nfTextosPDF`, `nfCssPDF` y `nfLogoPDF`. La versión `.es` la genera `Generar-Formulas.ps1` | 1 | T-20 |
| `scrTrabajos.pa.yaml` | Inicio (CU-3): cabecera LCM, filtros y lista de trabajos | 1 | T-21 |
| `scrTrabajo.pa.yaml` | Trabajo (CU-1, CU-2, CU-4): formulario, precio en vivo, guardar con sus movimientos, corregir, borrar y adjuntos | 1 y 2 | T-22, T-23, T-30 |
| `scrPresupuestos.pa.yaml` | Lista de presupuestos | 3 | T-40 |
| `scrPresupuesto.pa.yaml` | Presupuesto (CU-5 a CU-7): cálculo, PDF, aceptar y cancelar | 3 y 4 | T-40, T-41, T-51 |

## Montaje en Power Apps Studio

1. **App nueva:** Crear > Aplicación de lienzo en blanco, formato **Tableta**. Nombre: `App Laser`. Icono: [icono-lcm.png](../archivos/imagenes/icono-lcm.png).
2. **Datos:** SharePoint > sitio CONTROLTRABAJOSTALLER > `TABLA LASER`, `PRESUPUESTOS TABLA LASER`, `TABLA PRECIOS CORTE LASER`, `ENTRADAS ALMACEN`, `horas`, `ARTICULOS ALMACEN`, `MATERIALES`, `PROYECTOS`, `PROVEEDORES`, `PRECIOS HORAS` y `ENCARGADOS TALLER`. Durante las fases 1 a 4, las copias `… PRUEBA` en lugar de las reales.
   **Flujos** (fase 4): panel Power Automate > Agregar flujo > `LaserPDF` ([pdf/flujo-LaserPDF.md](../pdf/flujo-LaserPDF.md)).
3. **Medios:** sube [logo-lcm-completo.png](../archivos/imagenes/logo-lcm-completo.png) (símbolo y texto, fondo transparente) para la cabecera.
4. **Configuración > General > Límite de filas de datos:** `2000`.
5. **Fórmulas:** App > propiedad **Formulas**: pega `App.Formulas.es.fx` (Studio en español) o `App.Formulas.fx` (en inglés).
6. **Pantallas:** copia cada `.pa.yaml` y pégalo en la vista de árbol (clic derecho > **Pegar**). Pega todas antes de revisar errores, porque se llaman entre sí.
7. **App > StartScreen:** `=scrTrabajos`. Borra `Screen1`.
8. Guarda y publica.

## Tema Laser Cut Mallorca

Colores de [formato-pdf.md](../docs/formato-pdf.md#imagen-de-laser-cut-mallorca), como fórmulas con nombre (mismos nombres que en las otras apps, para poder copiar controles):

| Fórmula | Color | Uso |
|---|---|---|
| `nfColor` | `#e26f2e` | Botones principales, títulos, selección |
| `nfColorOscuro` | `#c2571b` | Botón pulsado, bordes de foco |
| `nfColorCabecera` | `#232629` | Barra superior (con el logo y texto `#ececec`) |
| `nfColorTexto` | `#232629` | Texto sobre fondo claro |
| `nfColorTextoSuave` | `#a8a6a5` | Etiquetas y texto secundario |
| `nfColorTextoCabecera` | `#ececec` | Texto sobre la cabecera |
| `nfColorExito` | `#1fa971` | Guardado correcto, Aceptar |
| `nfColorFondo` | `#f4f4f4` | Fondo de pantalla |
| `nfColorBorde` | `#d9d7d6` | Bordes de casillas y tarjetas |
| `nfColorAviso` / `nfColorError` | `#c2571b` / `#b3261e` | Avisos y errores |

Titulares en mayúsculas y negrita (`Font.'Segoe UI'`), en lugar de Big Shoulders Display, que Power Apps no tiene.

## Colecciones

| Colección | Dónde se carga | Qué tiene |
|---|---|---|
| `colTarifas` | Al arrancar | TABLA PRECIOS CORTE LASER (51 filas): `Title`, `field_1`, `field_2` |
| `colChaperos` | Al arrancar | `Filter('ARTICULOS ALMACEN', Campo1 = "chaperos")` con `MEDIDA` en kg: `ID`, `CODIGO`, `CONCEPTO`, `Material`, `Medida1`, `StockActual`, `UltimoPrecio` |
| `colMateriales` | Al arrancar | MATERIALES: `ID`, `Title`, `PesoEspecifico` |
| `colTrabajadores` | Al arrancar | PRECIOS HORAS: `ID` y `NOMBRE` de los activos. Mismo código que `APP CONTROL STOCK/app/scrSalida.pa.yaml` (OnVisible) |
| `colJobs` | Al abrir `scrTrabajo` con INTERNO | `Filter(PROYECTOS, ESTADO0 = "ABIERTO")`: `ID`, `Job_x0020_`, `QW`, `Descripci_x00f3_n` |

## Convenciones (heredadas de App Control Stock)

- Las columnas se escriben con el nombre interno; Studio las muestra con el visible. Si un nombre interno empieza por `_`, Studio no lo reconoce y se usa el visible.
- En los `.pa.yaml`, una fórmula que contenga `: ` va en bloque `|-`.
- Los `.pa.yaml` usan la sintaxis inglesa (`,`); en Studio en español se escribe con `;` y `;;` y coma decimal.
- Al leer una casilla numérica: `Value(Substitute(txt.Text, ".", ","), "es-ES")`.
- `<>` no es delegable en SharePoint: va en un `Filter` exterior. Los lookups se filtran por `.Value`, no por `.Id`.
- ENTRADAS ALMACEN y `horas` se buscan siempre por `ID`, nunca por `ALBARAN` ni `DOSSIER`.
- De PRECIOS HORAS solo se muestra `NOMBRE`.
- Si cambias algo en Studio, copia el código de la pantalla (clic derecho > **Ver código**) y actualiza aquí el fichero.
