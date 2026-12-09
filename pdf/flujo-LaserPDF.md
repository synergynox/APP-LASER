# Flujo `LaserPDF`

Convierte a PDF el HTML del presupuesto que monta la app (D-17), lo guarda en OneDrive y devuelve un enlace para abrirlo. Es una copia del flujo `PresupuestoPDF` de `prueba-presupuesto` con otra carpeta y otro nombre.

- **Cuenta:** la que decida negocio (T-07); propuesta, **workshop@synergynox.com**, como `PresupuestoPDF`. Las conexiones de OneDrive serán de esa cuenta aunque lo ejecute el operario desde la app.
- **Nombre:** `LaserPDF`, sin espacios ni guiones, porque la app lo llama por ese nombre.
- Solo usa conectores estándar (OneDrive for Business y Power Apps).

## Antes de empezar

En el OneDrive de la cuenta, crea la carpeta `Presupuestos Laser` y, dentro, la subcarpeta `temp`.

## Pasos

1. **+ Nuevo > Automatización > Flujo de nube > Instantáneo**. Nombre `LaserPDF`, desencadenador **Power Apps (V2)**.
2. En el desencadenador, añade dos entradas de tipo **Texto**:
   - `Nombre` (por ejemplo `LCM-73`)
   - `Html`
3. **OneDrive for Business > Crear archivo**. Renómbralo `Crear HTML temporal`.
   - Ruta de la carpeta: `/Presupuestos Laser/temp`
   - Nombre de archivo (expresión): `concat(triggerBody()['text'], '-', guid(), '.html')`
   - Contenido del archivo: la entrada dinámica **Html**

   > En **Nombre de archivo** solo debe haber la expresión. En el desencadenador V2, la primera entrada de texto es `triggerBody()['text']` y la segunda `triggerBody()['text_1']`.
4. **OneDrive for Business > Convertir archivo**. Renómbralo `Convertir a PDF`.
   - Archivo: el **Id** de `Crear HTML temporal`
   - Tipo de destino: `PDF`
5. **OneDrive for Business > Crear archivo**. Renómbralo `Guardar PDF`.
   - Ruta de la carpeta: `/Presupuestos Laser`
   - Nombre de archivo (expresión): `concat(triggerBody()['text'], '_', formatDateTime(convertFromUtc(utcNow(), 'Romance Standard Time'), 'yyyyMMdd-HHmm'), '.pdf')`
   - Contenido del archivo: el **Contenido del archivo** de `Convertir a PDF`
6. **OneDrive for Business > Eliminar archivo**. Renómbralo `Borrar HTML temporal`.
   - Archivo: el **Id** de `Crear HTML temporal`
7. **OneDrive for Business > Crear vínculo para compartir**. Renómbralo `Enlace al PDF`.
   - Archivo: el **Id** de `Guardar PDF`
   - Tipo de vínculo: `Ver`
   - Ámbito del vínculo: `Organización`
8. **Power Apps > Responder a una aplicación o flujo de Power Apps**. Añade una salida de tipo **Texto**:
   - Nombre: `enlace`
   - Valor: la **Web URL** de `Enlace al PDF`
9. **Guardar**.

## Añadirlo a la app

En Power Apps Studio: menú izquierdo **Power Automate** > **Agregar flujo** > `LaserPDF`. El botón **PDF** de `scrPresupuesto` lo llamará así:

```text
Set(varPdf, IfError(LaserPDF.Run("LCM-" & varPresupuesto.ID, lblPresPdfHtml.Text), Set(varPdfError, FirstError.Message); Blank()));
If(!IsBlank(varPdf),
    Patch('PRESUPUESTOS TABLA LASER', varPresupuesto, {EnlacePDF: varPdf.enlace});
    Launch(varPdf.enlace))
```

## Notas

- Cada impresión crea un PDF nuevo con fecha y hora en el nombre (`LCM-73_20261210-0930.pdf`): queda el historial de lo enviado.
- Si el flujo falla antes del paso 6, puede quedar algún `.html` en `temp`: se borra a mano.
