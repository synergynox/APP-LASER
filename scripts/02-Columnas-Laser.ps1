#Requires -Version 7.2
<#
.SYNOPSIS
    Columnas nuevas de TABLA LASER y PRESUPUESTOS TABLA LASER, y lista nueva LASER PERMISOS (T-10, T-11, T-13).

.DESCRIPTION
    Con -Destino Prueba (por defecto) crea copias de prueba vacías, con los MISMOS nombres internos
    que las reales, para construir y probar la app sin tocar datos reales:
      - TABLA LASER PRUEBA y PRESUPUESTOS TABLA LASER PRUEBA: columnas existentes que usa la app
        (field_1 ... field_15, Campo1, Campo10, extras, Campo11 calculada...) más las nuevas.
      - ENTRADAS ALMACEN PRUEBA y horas PRUEBA: solo las columnas que escribe la app, con lookups
        a las listas reales (ARTICULOS ALMACEN, PROVEEDORES, PROYECTOS, PRECIOS HORAS).
      - LASER PERMISOS PRUEBA.
    Con -Destino Real solo AÑADE las columnas nuevas a TABLA LASER y PRESUPUESTOS TABLA LASER
    (no toca las existentes ni los datos) y crea LASER PERMISOS.

    Columnas nuevas: docs/modelo-datos.md.
    Lo que ya existe no se toca, así que se puede volver a lanzar. Sin -Confirmar solo muestra lo
    que haría. Si SharePoint crea una columna con otro nombre interno, el script se detiene
    (comprobar con 01-Esquema-Laser.ps1 -Destino Prueba, V-F0-01). Los correos de LASER PERMISOS
    los añade negocio a mano y no van al repositorio.

.EXAMPLE
    ./02-Columnas-Laser.ps1                             # simulación sobre las copias de prueba
    ./02-Columnas-Laser.ps1 -Confirmar                  # crea las copias de prueba
    ./02-Columnas-Laser.ps1 -Destino Real               # simulación sobre las listas reales
    ./02-Columnas-Laser.ps1 -Destino Real -Confirmar    # aplica en las listas reales
#>
param(
    [ValidateSet('Prueba', 'Real')] [string] $Destino = 'Prueba',
    [switch] $Confirmar
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Conectar.ps1"

$prueba = $Destino -eq 'Prueba'
$sufijo = if ($prueba) { ' PRUEBA' } else { '' }
$sufijoUrl = if ($prueba) { 'Prueba' } else { '' }

# --- Utilidades (las mismas de APP CONTROL STOCK/scripts/03-Columnas-Listas.ps1) ---------------

function Campo([string]$Tipo, [string]$Nombre, [hashtable]$Atributos = @{}, [string]$Interior = '') {
    $attrs = [ordered]@{ ID = "{$([guid]::NewGuid())}"; Type = $Tipo; Name = $Nombre; StaticName = $Nombre; DisplayName = $Nombre; Required = 'FALSE' }
    foreach ($k in $Atributos.Keys) { $attrs[$k] = $Atributos[$k] }
    $a = ($attrs.GetEnumerator() | ForEach-Object { "$($_.Key)=`"$([Security.SecurityElement]::Escape([string]$_.Value))`"" }) -join ' '
    if ($Interior) { "<Field $a>$Interior</Field>" } else { "<Field $a />" }
}

function Opciones([string[]]$Valores, [string]$Defecto = '') {
    $x = '<CHOICES>' + (($Valores | ForEach-Object { "<CHOICE>$_</CHOICE>" }) -join '') + '</CHOICES>'
    if ($Defecto) { $x += "<Default>$Defecto</Default>" }
    $x
}

function Get-Lista([string]$Titulo) { Get-PnPList | Where-Object Title -eq $Titulo | Select-Object -First 1 }

function New-Lista([string]$Titulo, [string]$Url) {
    $l = Get-Lista $Titulo
    if ($l) { Write-Host "`n$Titulo (ya existe, $($l.ItemCount) elementos)" -ForegroundColor Cyan; return $l }
    if (-not $Confirmar) { Write-Host "`n$Titulo se crearía en Lists/$Url (simulación)" -ForegroundColor Yellow; return $null }
    New-PnPList -Title $Titulo -Url "Lists/$Url" -Template GenericList -OnQuickLaunch:$false | Out-Null
    $l = Get-Lista $Titulo
    Set-PnPField -List $l -Identity Title -Values @{ Required = $false } | Out-Null
    Write-Host "`n$Titulo creada en Lists/$Url" -ForegroundColor Cyan
    $l
}

function Add-Campo($ListaObj, [string]$Xml, [string]$Visible) {
    $nombre = ([xml]$Xml).Field.Name
    $txt = if ($Visible -and $Visible -ne $nombre) { "$nombre («$Visible»)" } else { $nombre }
    if (-not $ListaObj) { Write-Host "    + $txt (simulación)" -ForegroundColor Yellow; return }
    if (Get-PnPField -List $ListaObj | Where-Object InternalName -eq $nombre) { Write-Host "    = $txt ya existe" -ForegroundColor DarkGray; return }
    if (-not $Confirmar) { Write-Host "    + $txt (simulación)" -ForegroundColor Yellow; return }
    Add-PnPFieldFromXml -List $ListaObj -FieldXml $Xml | Out-Null
    $creado = Get-PnPField -List $ListaObj -Identity ([guid]([xml]$Xml).Field.ID)
    if ($creado.InternalName -ne $nombre) { throw "La columna '$nombre' se ha creado con nombre interno '$($creado.InternalName)'." }
    if ($Visible -and $Visible -ne $nombre) { Set-PnPField -List $ListaObj -Identity $nombre -Values @{ Title = $Visible } | Out-Null }
    Write-Host "    + $txt" -ForegroundColor Cyan
}

function Lookup($ListaObj, [string]$Nombre, $Destino, [string]$Campo, [string]$Visible) {
    if (-not $Destino) { Write-Host "    + $Nombre («$Visible», lookup) (simulación)" -ForegroundColor Yellow; return }
    Add-Campo $ListaObj (Campo Lookup $Nombre @{ List = "{$($Destino.Id)}"; ShowField = $Campo }) $Visible
}

function Get-Real([string]$Titulo) {
    $l = Get-Lista $Titulo
    if (-not $l) { throw "No existe la lista $Titulo." }
    $l
}

$proyectos   = Get-Real 'PROYECTOS'
$proveedores = Get-Real 'PROVEEDORES'
$articulos   = Get-Real 'ARTICULOS ALMACEN'
$trabajadores = Get-Real 'PRECIOS HORAS'
$materiales = 'INOX', 'INOX PULIDO', 'ALUMINIO 5083', 'ALUMINIO 6083', 'HIERRO', 'ACERO NAVAL', 'BRONCE', 'DUPLEX', 'LATON'

# --- 1. Copias de ENTRADAS ALMACEN y horas (solo prueba) -----------------------------------------
$lEA = $null
if ($prueba) {
    $lEA = New-Lista 'ENTRADAS ALMACEN PRUEBA' 'EntradasAlmacenPrueba'
    Add-Campo $lEA (Campo DateTime FECHA @{ Format = 'DateOnly'; Required = 'TRUE' }) 'FECHA'
    Lookup $lEA CODIGO $articulos 'CODIGO' 'CODIGO'
    Lookup $lEA PROVEEDOR $proveedores 'NOMBRE_x0020_O_x0020_RAZ_x00d3_N' 'PROVEEDOR'
    Add-Campo $lEA (Campo Text ALBARAN @{ MaxLength = '255'; Indexed = 'TRUE' }) 'ALBARAN'
    Add-Campo $lEA (Campo Number CANTIDAD) 'CANTIDAD ENTRADA'
    Add-Campo $lEA (Campo Number CANTIDADSALIDA) 'CANTIDAD SALIDA'
    Add-Campo $lEA (Campo Number PRECIO @{ Required = 'TRUE' }) 'PRECIO'
    Add-Campo $lEA (Campo Number DESCUENTO @{ Percentage = 'TRUE' }) 'DESCUENTO'
    Add-Campo $lEA (Campo Number Campo1 @{ Percentage = 'TRUE' }) 'MARGEN'
    Lookup $lEA PROYECTO $proyectos 'Job_x0020_' 'JOB NUMBER'
    Lookup $lEA TRABAJADOR $trabajadores 'NOMBRE' 'TRABAJADOR'
    Add-Campo $lEA (Campo Text EXTRADESCRIPCION @{ MaxLength = '255' }) 'EXTRA DESCRIPCION'

    $lHo = New-Lista 'horas PRUEBA' 'horasPrueba'
    Add-Campo $lHo (Campo DateTime FECHA @{ Format = 'DateOnly' }) 'FECHA'
    Add-Campo $lHo (Campo Number HORAS) 'HORAS'
    Add-Campo $lHo (Campo Text TIPO_x0020_HORA @{ MaxLength = '255' }) 'TIPO HORA'
    Lookup $lHo NOMBRE $trabajadores 'NOMBRE' 'NOMBRE'
    Lookup $lHo DOSSIER $proyectos 'Job_x0020_' 'JOB NUMBER'
    Add-Campo $lHo (Campo Note DESCRIPCI_x00d3_N @{ NumLines = '6'; RichText = 'FALSE' }) 'DESCRIPCIÓN'
} else {
    $lEA = Get-Real 'ENTRADAS ALMACEN'
}

# --- 2. Columnas existentes de las listas láser (solo prueba) ------------------------------------
function Add-ColumnasLaser($l, [bool]$EsPresupuesto) {
    Add-Campo $l (Campo Note field_1 @{ NumLines = '6'; RichText = 'FALSE' }) 'BARCO'
    Add-Campo $l (Campo Note field_2 @{ NumLines = '6'; RichText = 'FALSE' }) 'DESCRIPCIÓN'
    Add-Campo $l (Campo Number field_3) 'UNIDADES'
    Add-Campo $l (Campo Choice field_4 @{ Format = 'Dropdown'; FillInChoice = 'FALSE' } (Opciones $materiales)) 'MATERIAL'
    Add-Campo $l (Campo Number field_5) 'ESPESOR'
    Add-Campo $l (Campo Note field_6 @{ NumLines = '6'; RichText = 'FALSE' } $(if ($EsPresupuesto) { '<Default>BUENO</Default>' } else { '' })) 'CALIDAD DE CORTE'
    Add-Campo $l (Campo Note field_7 @{ NumLines = '6'; RichText = 'FALSE' }) 'NOMBRE DEL PEDIDO'
    Add-Campo $l (Campo Number field_8) 'OPERACIÓN'
    Add-Campo $l (Campo Note field_9 @{ NumLines = '6'; RichText = 'FALSE' }) 'RESPONSABLE'
    Add-Campo $l (Campo Choice field_10 @{ Format = 'Dropdown'; FillInChoice = 'FALSE' } (Opciones 'SI', 'NO' $(if ($EsPresupuesto) { 'NO' } else { '' }))) 'MATERIAL SYNERGY'
    Add-Campo $l (Campo Number field_11) 'LARGO'
    Add-Campo $l (Campo Number field_12) 'ANCHO'
    Add-Campo $l (Campo Number field_13) 'PESO'
    Add-Campo $l (Campo Number field_14) 'LONGITUD CORTE'
    Add-Campo $l (Campo Number field_15) 'TIEMPO OPERARIO'
    Add-Campo $l (Campo Currency Campo1 @{ LCID = '3082' }) 'IMPORTE MATERIAL'
    Add-Campo $l (Campo Currency Campo10 @{ LCID = '3082' }) 'IMPORTE CORTE'
    Add-Campo $l (Campo Currency extras @{ LCID = '3082' }) 'EXTRAS TRABAJOS'
    $refs = '<FieldRefs><FieldRef Name="Campo10" /><FieldRef Name="Campo1" /><FieldRef Name="extras" /></FieldRefs>'
    Add-Campo $l (Campo Calculated Campo11 @{ ResultType = 'Currency'; LCID = '3082' } "<Formula>=[IMPORTE CORTE]+[IMPORTE MATERIAL]+[EXTRAS TRABAJOS]</Formula>$refs") 'TOTAL IMPORTE'
    Add-Campo $l (Campo Number TARIFA @{ Decimals = '4' } '<Default>0.04</Default>') 'TARIFA'
    if ($EsPresupuesto) {
        Add-Campo $l (Campo Choice ESTADO @{ Format = 'Dropdown'; FillInChoice = 'FALSE'; Required = 'TRUE' } (Opciones 'PENDIENTE', 'ACEPTADO', 'CANCELADO' 'PENDIENTE')) 'ESTADO'
        Add-Campo $l (Campo Number MARGEN) 'MARGEN'
        Add-Campo $l (Campo Number PRECIOMATERIAL @{ Decimals = '4' }) 'PRECIO MATERIAL'
        Add-Campo $l (Campo Number IDMATERIAL) 'ID MATERIAL'
    } else {
        Add-Campo $l (Campo Boolean Campo12 @{} '<Default>0</Default>') 'FACTURADO'
        Add-Campo $l (Campo Text Campo13 @{ MaxLength = '255' }) 'FACTURA'
        Lookup $l JOB_x0020_NUMER $proyectos 'Job_x0020_' 'JOB NUMER'
        Lookup $l ID_x0020_MATERAIL_x0020_DE_x0020 $lEA 'ID' 'ID MATERIAL DE STOCK'
        Add-Campo $l (Campo Number PRESUPUESTO) 'PRESUPUESTO'
    }
}

# --- 3. TABLA LASER ---------------------------------------------------------------------------------
if ($prueba) {
    $lTL = New-Lista 'TABLA LASER PRUEBA' 'TablaLaserPrueba'
    Add-ColumnasLaser $lTL $false
} else {
    $lTL = Get-Real 'TABLA LASER'
    Write-Host "`nTABLA LASER ($($lTL.ItemCount) elementos): solo se añaden columnas" -ForegroundColor Cyan
}
# Columnas nuevas (docs/modelo-datos.md)
Add-Campo $lTL (Campo DateTime FechaTrabajo @{ Format = 'DateOnly' } '<Default>[today]</Default>') 'Fecha trabajo'
Lookup $lTL Operario $trabajadores 'NOMBRE' 'Operario'
Add-Campo $lTL (Campo Text TipoHora @{ MaxLength = '20' } '<Default>n</Default>') 'Tipo hora'
Lookup $lTL CodigoMaterial $articulos 'CODIGO' 'Artículo material'
Add-Campo $lTL (Campo Number PrecioMaterial @{ Decimals = '4'; Min = '0' }) 'Precio material'
Add-Campo $lTL (Campo Number MargenMaterial @{ Min = '0'; Max = '0.5' }) 'Margen material'
Add-Campo $lTL (Campo Currency CorteBruto @{ LCID = '3082' }) 'Corte bruto'
Add-Campo $lTL (Campo Number DescuentoCorte @{ Min = '0'; Max = '1' }) 'Descuento corte'
Add-Campo $lTL (Campo Boolean MinimoAplicado @{} '<Default>0</Default>') 'Mínimo aplicado'
Add-Campo $lTL (Campo Currency RecargoHoras @{ LCID = '3082' }) 'Recargo horas'
Add-Campo $lTL (Campo Number IdCorteEA) 'Id corte'
Add-Campo $lTL (Campo Number IdHoras) 'Id horas'

# --- 4. PRESUPUESTOS TABLA LASER -----------------------------------------------------------------
if ($prueba) {
    $lPr = New-Lista 'PRESUPUESTOS TABLA LASER PRUEBA' 'PresupuestosTablaLaserPrueba'
    Add-ColumnasLaser $lPr $true
} else {
    $lPr = Get-Real 'PRESUPUESTOS TABLA LASER'
    Write-Host "`nPRESUPUESTOS TABLA LASER ($($lPr.ItemCount) elementos): solo se añaden columnas" -ForegroundColor Cyan
}
Add-Campo $lPr (Campo DateTime FechaPresupuesto @{ Format = 'DateOnly' } '<Default>[today]</Default>') 'Fecha presupuesto'
Add-Campo $lPr (Campo Choice Idioma @{ Format = 'Dropdown'; FillInChoice = 'FALSE' } (Opciones 'ES', 'EN' 'ES')) 'Idioma'
Add-Campo $lPr (Campo Currency CorteBruto @{ LCID = '3082' }) 'Corte bruto'
Add-Campo $lPr (Campo Number DescuentoCorte @{ Min = '0'; Max = '1' }) 'Descuento corte'
Add-Campo $lPr (Campo Boolean MinimoAplicado @{} '<Default>0</Default>') 'Mínimo aplicado'
Add-Campo $lPr (Campo Currency RecargoHoras @{ LCID = '3082' }) 'Recargo horas'
Add-Campo $lPr (Campo Number TrabajoCreado) 'Trabajo creado'
Add-Campo $lPr (Campo URL EnlacePDF @{ Format = 'Hyperlink' }) 'Enlace PDF'

# --- 5. LASER PERMISOS ---------------------------------------------------------------------------
$lPe = New-Lista "LASER PERMISOS$sufijo" "LaserPermisos$sufijoUrl"
if ($lPe) { Write-Host "    = Title (correo en minúsculas, una fila por cuenta)" -ForegroundColor DarkGray }
Add-Campo $lPe (Campo Choice Nivel @{ Format = 'Dropdown'; FillInChoice = 'FALSE'; Required = 'TRUE' } (Opciones 'EDITAR', 'VER' 'VER')) 'Nivel'

# --- Fin --------------------------------------------------------------------------------------------
$param = if ($Destino -eq 'Real') { ' -Destino Real' } else { '' }
if (-not $Confirmar) { Write-Host "`nSimulación ($Destino): no se ha cambiado nada. Para aplicar: ./02-Columnas-Laser.ps1$param -Confirmar" -ForegroundColor Yellow }
else { Write-Host "`nHecho ($Destino)." -ForegroundColor Green }
