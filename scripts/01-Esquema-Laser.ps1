#Requires -Version 7.2
<#
.SYNOPSIS
    SOLO LECTURA. Esquema de las listas de la App Laser y comprobaciones de datos.

.DESCRIPTION
    - Esquema (visible, interno, tipo, obligatorio, default, lookup, opciones) de TABLA LASER,
      PRESUPUESTOS TABLA LASER y TABLA PRECIOS CORTE LASER. Con -Destino Prueba,
      de sus copias ... PRUEBA y de ENTRADAS ALMACEN PRUEBA y horas PRUEBA.
    - Tarifas (material, espesor, €/mm).
    - Comprueba que existen el Job LASER, el proveedor LASER, el artículo LASER y STOCK synergy.
    - Resumen de los artículos de chaperos por material y grosor, y cuántos no tienen UltimoPrecio.

    No lee datos de PRECIOS HORAS ni correos de ENCARGADOS TALLER (solo su número de filas).
    Deja los esquemas en archivos/ (no se suben al repositorio).

.EXAMPLE
    ./01-Esquema-Laser.ps1
    ./01-Esquema-Laser.ps1 -Destino Prueba
#>
param(
    [ValidateSet('Real', 'Prueba')] [string] $Destino = 'Real'
)
. "$PSScriptRoot\Conectar.ps1"

$Salida = Join-Path $PSScriptRoot '..\archivos'
New-Item -ItemType Directory -Force $Salida | Out-Null

$sufijo = if ($Destino -eq 'Prueba') { ' PRUEBA' } else { '' }
$listas = @("TABLA LASER$sufijo", "PRESUPUESTOS TABLA LASER$sufijo", 'TABLA PRECIOS CORTE LASER')
if ($Destino -eq 'Prueba') { $listas += 'ENTRADAS ALMACEN PRUEBA', 'horas PRUEBA' }

function Get-Esquema([string]$Lista) {
    $l = Get-PnPList | Where-Object Title -eq $Lista | Select-Object -First 1
    if (-not $l) { Write-Host "`n== ${Lista}: NO EXISTE" -ForegroundColor Red; return }
    Write-Host "`n== $Lista ($($l.ItemCount) elementos)" -ForegroundColor Cyan
    $filas = Get-PnPField -List $Lista |
        Where-Object { -not $_.Hidden -and ($_.CanBeDeleted -or $_.InternalName -in 'Title', 'ID') } |
        ForEach-Object {
            $lookup = ''
            if ($_.TypeAsString -like 'Lookup*') {
                $c2 = Get-PnPField -List $Lista -Identity $_.InternalName
                $destino = try { (Get-PnPList -Identity ([guid]$c2.LookupList)).Title } catch { $c2.LookupList }
                $lookup = "$destino.$($c2.LookupField)"
            }
            [pscustomobject]@{
                Visible  = $_.Title
                Interno  = $_.InternalName
                Tipo     = $_.TypeAsString
                Req      = $_.Required
                Default  = $_.DefaultValue
                Lookup   = $lookup
                Opciones = if ($_.TypeAsString -like 'Choice*') { $_.Choices -join ' | ' } else { '' }
                Formula  = if ($_.TypeAsString -eq 'Calculated') { $_.Formula } else { '' }
            }
        }
    $filas | Format-Table -AutoSize | Out-String -Width 300 | Out-Host
    $filas | Export-Csv (Join-Path $Salida "esquema-$($Lista -replace '\s','_').csv") -NoTypeInformation -Encoding utf8
}

foreach ($lista in $listas) { Get-Esquema $lista }

# --- Tarifas
Write-Host "`n== Tarifas" -ForegroundColor Cyan
Get-PnPListItem -List 'TABLA PRECIOS CORTE LASER' -PageSize 500 |
    ForEach-Object { [pscustomobject]@{ Material = $_['Title']; Espesor = $_['field_1']; Tarifa = $_['field_2'] } } |
    Sort-Object Material, Espesor | Format-Table -AutoSize | Out-Host

# --- Datos fijos que usa la app
Write-Host "`n== Datos fijos" -ForegroundColor Cyan
$job = Get-PnPListItem -List 'PROYECTOS' -Query "<View><Query><Where><Eq><FieldRef Name='Job_x0020_'/><Value Type='Text'>LASER</Value></Eq></Where></Query></View>"
"Job LASER: " + $(if ($job) { "ID $($job.Id), estado $($job['ESTADO0'])" } else { 'NO EXISTE' })
$prov = Get-PnPListItem -List 'PROVEEDORES' -PageSize 1000 | Where-Object { $_['NOMBRE_x0020_O_x0020_RAZ_x00d3_N'] -in 'LASER', 'STOCK synergy' }
$prov | ForEach-Object { "Proveedor '$($_['NOMBRE_x0020_O_x0020_RAZ_x00d3_N'])': ID $($_.Id)" }
$art = Get-PnPListItem -List 'ARTICULOS ALMACEN' -Query "<View><Query><Where><Eq><FieldRef Name='CODIGO'/><Value Type='Text'>LASER</Value></Eq></Where></Query></View>"
"Artículo LASER: " + $(if ($art) { "ID $($art.Id), '$($art['CONCEPTO'])'" } else { 'NO EXISTE' })
"ENCARGADOS TALLER: " + (Get-PnPList -Identity 'ENCARGADOS TALLER').ItemCount + " filas (no se muestran los correos)"

# --- Chaperos
Write-Host "`n== Chaperos por material" -ForegroundColor Cyan
$cha = Get-PnPListItem -List 'ARTICULOS ALMACEN' -PageSize 2000 -Fields CODIGO, Campo1, Material, Medida1, MEDIDA, UltimoPrecio |
    Where-Object { $_['Campo1'] -match '(?i)^chaperos$' }
$cha | Group-Object { if ($_['Material']) { $_['Material'].LookupValue } else { '(sin material)' } } | Sort-Object Count -Descending |
    ForEach-Object { '{0,4} {1}  grosores: {2}' -f $_.Count, $_.Name, (($_.Group | ForEach-Object { [double]$_['Medida1'] } | Sort-Object -Unique) -join ' ') }
"Total: $($cha.Count) · sin UltimoPrecio: $(($cha | Where-Object { -not $_['UltimoPrecio'] }).Count) · no en kg: $(($cha | Where-Object { $_['MEDIDA'] -notmatch '(?i)^kgs?$' }).Count)"
