# Formato del PDF del presupuesto

Cómo se genera el PDF del presupuesto láser y qué aspecto tiene. Se imprime en español o en inglés según `Idioma`. Mantiene los **mismos campos** que el PDF de la app vieja (presupuesto 49), con la imagen de Laser Cut Mallorca (D-3, D-17).

## Generación (solo conectores estándar)

El mismo método de `prueba-presupuesto` (su `docs/formato-pdf.md`):

1. **La app monta el HTML** en la etiqueta oculta `lblPresPdfHtml` de `scrPresupuesto`: cabecera, datos del cliente, corte, importes, condiciones y pie, con los textos del idioma. Textos, CSS y logo están en `App.Formulas.fx` (`nfTextosPDF`, `nfCssPDF`, `nfLogoPDF`).
2. La app llama al flujo `LaserPDF` (disparador Power Apps V2) con el nombre del archivo y el HTML.
3. El flujo crea un `.html` temporal en OneDrive, lo convierte a PDF con **OneDrive for Business → Convertir archivo**, guarda el PDF en la carpeta `Presupuestos Laser` (`LCM-<nº>_<yyyyMMdd-HHmm>.pdf`), borra el temporal y devuelve un vínculo de solo lectura para la organización (T-07).
4. La app guarda el vínculo en `EnlacePDF` y lo abre en una pestaña nueva.

Pasos del flujo: [pdf/flujo-LaserPDF.md](../pdf/flujo-LaserPDF.md).

**Limitaciones de la conversión con OneDrive** (comprobadas en `prueba-presupuesto`): maquetar con tablas y CSS en `<style>`, sin flexbox ni grid; el logo en base64; **no pinta fondos de color** (el color va en texto y bordes); no numera páginas. Un presupuesto láser cabe en una página.

## Maquetación

A4 vertical, márgenes de unos 15 mm, fondo blanco. Una barra vertical naranja a la izquierda (borde izquierdo de 4 px en `#e26f2e`), como la azul del PDF viejo.

```text
┃ [LOGO LCM]                                   ┃
┃              PRESUPUESTO Nº 49                ┃  ← naranja, mayúsculas
┃              Fecha: 20 agosto 2026            ┃  ← gris
┃ SYNERGY NOX S.L. · C/ Can Valero 31, Palma de Mallorca
┃ Tel. 685 483 195 · laser@synergynox.com
┃─────────────────────────────────────────────── ← línea naranja
┃ TIPO CLIENTE: INTERNO     CLIENTE: …
┃ NOMBRE PEDIDO: …          RESPONSABLE: …
┃ DESCRIPCIÓN: …
┃ CALIDAD DE CORTE: BUENO
┃───────────────────────────────────────────────
┃ UNIDADES: 5               MATERIAL: INOX PULIDO
┃ MATERIAL DE SYNERGY: SI   ESPESOR: 2 mm
┃ LARGO: 200 mm             ANCHO: 200 mm
┃ PESO: 0,64 kg             LONGITUD DE CORTE: 3.520,36 mm
┃───────────────────────────────────────────────
┃                         Importe corte     80,00 €
┃                         Importe material   7,17 €
┃                         Extras (si hay)      — 
┃                         TOTAL             87,17 €  ← naranja, negrita
┃                         IVA no incluido
┃───────────────────────────────────────────────
┃ Condiciones del presupuesto
┃ Validez · IVA · Plazo · Forma de pago · texto
┃ Banco Sabadell · IBAN ES81 0081 0486 5500 0113 4523
┃─────────────────────────────────────────────── ← doble línea naranja / gris (como el logo)
┃ LASER CUT MALLORCA · laser@synergynox.com · 685 483 195
```

Reglas:
- Importes con **2 decimales** (el PDF viejo mostraba 5 y multiplicaba el total por 10: D-19).
- Sin Material Synergy: no salen peso ni importe de material; `MATERIAL DE SYNERGY: NO`.
- Sin extras: no sale la línea.
- Los campos vacíos (pedido, responsable…) se muestran vacíos, como en el PDF viejo.
- No se muestran la tarifa €/mm, el desglose de descuento, mínimo o recargo, ni el operario. Son datos internos.
- Fecha en formato largo: `20 agosto 2026` / `20 August 2026`.

## Formato de números

| Dato | ES | EN |
|---|---|---|
| Importe | `1.130,00 €` | `€1,130.00` |
| Medida | `3.520,36 mm` | `3,520.36 mm` |
| Peso | `0,64 kg` | `0.64 kg` |

## Textos ES / EN

| Clave | ES | EN |
|---|---|---|
| titulo | PRESUPUESTO Nº | QUOTATION No. |
| fecha | Fecha | Date |
| tipo_cliente | Tipo cliente | Customer type |
| tipo INTERNO / ASTILLEROS / EXTERNO | Interno / Astilleros / Externo | Internal / Shipyard / External |
| cliente | Cliente | Customer |
| pedido | Nombre pedido | Order name |
| responsable | Responsable | Contact person |
| descripcion | Descripción | Description |
| calidad | Calidad de corte | Cut quality |
| unidades | Unidades | Units |
| material | Material | Material |
| material_synergy | Material de Synergy | Material supplied by Synergy |
| si / no | Sí / No | Yes / No |
| espesor | Espesor | Thickness |
| largo | Largo | Length |
| ancho | Ancho | Width |
| peso | Peso | Weight |
| longitud | Longitud de corte | Cutting length |
| importe_corte | Importe corte | Cutting |
| importe_material | Importe material | Material |
| extras | Trabajos extra | Additional work |
| total | TOTAL | TOTAL |
| sin_iva | IVA no incluido | VAT not included |
| condiciones | Condiciones del presupuesto | Quotation terms |

### Condiciones (las del PDF viejo; T-04)

| ES | EN |
|---|---|
| **Validez de la oferta:** 30 días desde la fecha de emisión | **Validity:** 30 days from the date of issue |
| **Impuesto IVA:** no está incluido el 21 % de IVA | **VAT:** 21% VAT not included |
| **Plazo estimado:** a confirmar según disponibilidad de material y carga de trabajo | **Lead time:** to be confirmed depending on material availability and workload |
| **Forma de pago:** por transferencia bancaria o tarjeta en las oficinas | **Payment:** bank transfer or card at our offices |
| La oferta está basada en la información disponible en la fecha de emisión. Cualquier modificación o trabajo adicional será presupuestado por separado. | This quotation is based on the information available on the date of issue. Any change or additional work will be quoted separately. |

## Imagen de Laser Cut Mallorca

Del manual de marca *LCM Brand Identity*, junio de 2026.

| Rol | Nombre | Hex | Uso en la app | Uso en el PDF |
|---|---|---|---|---|
| Primario | Synergy Orange | `#e26f2e` | Botones principales, títulos, selección | Título, total, líneas, barra lateral |
| Primario BIF | Dark Orange | `#c2571b` | Botón pulsado, bordes | Primera línea del pie |
| Secundario | Navy Grey | `#232629` | Cabecera y fondo de la barra superior | Texto principal |
| Neutro | Steel Grey | `#a8a6a5` | Texto secundario, bordes, campos de solo lectura | Etiquetas, segunda línea del pie |
| Acento / CTA | Contrast Green | `#1fa971` | Confirmaciones (Guardar correcto, Aceptar) | — |
| Texto | Light Grey | `#ececec` | Texto sobre la cabecera oscura | — |

**Tipografía de la marca:** Big Shoulders Display (titulares en mayúsculas), Mont (texto) e Inter (web). Ni Power Apps ni el conversor de OneDrive las tienen:
- **App:** titulares en `Font.'Segoe UI'` negrita y mayúsculas; texto en `Font.'Segoe UI'`.
- **PDF:** `font-family: 'Arial Narrow', Arial, sans-serif` en mayúsculas y negrita para los títulos (lo más parecido a Big Shoulders); Arial para el texto.

**Logos** (recortados del manual de marca; pedir los originales, T-05):

| Archivo | Fondo | Uso |
|---|---|---|
| [logo-lcm-claro.png](../archivos/imagenes/logo-lcm-claro.png) | Blanco | **PDF** (base64 en `nfLogoPDF`) |
| [logo-lcm-oscuro.png](../archivos/imagenes/logo-lcm-oscuro.png) | Navy | Cabecera de la app (icono + texto) |
| [logo-lcm-texto-oscuro.png](../archivos/imagenes/logo-lcm-texto-oscuro.png) | Navy | Pantalla de inicio o sin permiso |
| [icono-lcm.png](../archivos/imagenes/icono-lcm.png) | Navy | Icono de la app |
| [monograma-lcm.png](../archivos/imagenes/monograma-lcm.png) | Navy redondeado sobre blanco | Alternativa para el icono (LCM) |

## Datos de la empresa en el PDF

| Dato | Valor |
|---|---|
| Razón social | SYNERGY NOX S.L. |
| Dirección | C/ Can Valero 31, Palma de Mallorca |
| Teléfono | 685 483 195 |
| Email | laser@synergynox.com |
| Banco | Banco Sabadell · IBAN ES81 0081 0486 5500 0113 4523 |
