# Scripts

Scripts PnP.PowerShell (PowerShell 7.2+) contra el sitio CONTROLTRABAJOSTALLER.

| Script | Qué hace |
|---|---|
| `Conectar.ps1` | Conecta con el sitio de `config.psd1`. Copiado de `APP CONTROL STOCK/scripts/` |
| `config.psd1` | URL del sitio y ClientId de la app de Entra ID (ya registrada desde `prueba-presupuesto`). No contiene secretos |
| `01-Esquema-Laser.ps1` | **Solo lectura.** Esquema de las listas láser (o de sus copias, con `-Destino Prueba`), tarifas, existencia del Job, proveedor y artículo `LASER` y de `STOCK synergy`, y resumen de los chaperos. Deja CSV en `archivos/`. No lee datos de PRECIOS HORAS ni correos |
| `02-Columnas-Laser.ps1` | Columnas nuevas de TABLA LASER y PRESUPUESTOS TABLA LASER ([modelo-datos.md](../docs/modelo-datos.md)). Por defecto (`-Destino Prueba`) crea copias vacías con los mismos nombres internos: `TABLA LASER PRUEBA`, `PRESUPUESTOS TABLA LASER PRUEBA`, `ENTRADAS ALMACEN PRUEBA` y `horas PRUEBA` (creadas el 09/12/2026). `-Destino Real` solo añade columnas a las listas reales (T-13). Lo que existe no se toca. Los permisos usan `ENCARGADOS TALLER`, que ya existe (D-22) |

Los scripts que cambian SharePoint simulan si no se les pasa `-Confirmar` y, por defecto, trabajan sobre las copias de prueba.

Uso:

```powershell
cd scripts
./01-Esquema-Laser.ps1
./02-Columnas-Laser.ps1               # simulación
./02-Columnas-Laser.ps1 -Confirmar    # crea las copias de prueba
./01-Esquema-Laser.ps1 -Destino Prueba
```
