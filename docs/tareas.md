# Tareas

Lista **única** de tareas pendientes de la App Laser. Los demás documentos explican el porqué y el cómo, y enlazan aquí con `(T-xx)`. Las reglas para mantenerla están en [CLAUDE.md](../CLAUDE.md#mantenimiento-de-tareas): cada pendiente nuevo se añade aquí y cada tema resuelto se **borra** de aquí (las decisiones pasan a [decisiones.md](decisiones.md)).

**Estado:** ⬜ Pendiente · 🟡 En curso · ⛔ Bloqueada. Las tareas hechas no se marcan: se borran.

**Responsable:**
- **Negocio:** dirección o responsable de Synergy. Decide y aporta material.
- **Desarrollo:** quien construye las listas, la app y los flujos.
- **Operario:** usa y prueba la app en la máquina.

## Resumen

| Bloque | Pendientes |
|---|---|
| [A. Decisiones y material](#a-decisiones-y-material-bloquean-el-arranque) | 8 |
| [Fase 0 · Preparación](#fase-0--preparación) | 4 |
| [Fase 1 · Trabajos de corte](#fase-1--trabajos-de-corte) | 4 |
| [Fase 2 · Adjuntos](#fase-2--adjuntos) | 1 |
| [Fase 3 · Presupuestos](#fase-3--presupuestos) | 2 |
| [Fase 4 · PDF](#fase-4--pdf) | 3 |
| [Fase 5 · Piloto y puesta en marcha](#fase-5--piloto-y-puesta-en-marcha) | 3 |
| [Verificación](#verificación) | 2 |

Las fases se describen en [plan-lanzamiento.md](plan-lanzamiento.md).

---

## A. Decisiones y material (bloquean el arranque)

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Confirmar el `NOMBRE` exacto del operario por defecto en PRECIOS HORAS (en `horas` aparece `ANGEL M`) y que tiene `PARTES TRABAJO` y no está de `BAJA` | Negocio | — | ⬜ |
| T-02 | Dar las cuentas de `LASER PERMISOS` y su nivel (EDITAR o VER). No se suben al repositorio | Negocio | — | ⬜ |
| T-03 | Validar las equivalencias de material ([modelo-datos.md](modelo-datos.md#equivalencias-de-material-nfmaterialeslaser)): si `ALUMINIO 6083` es en realidad 6082, y qué hacer con BRONCE, que no tiene chapa en chaperos | Negocio | — | ⬜ |
| T-04 | Validar los textos ES/EN de las condiciones del PDF ([formato-pdf.md](formato-pdf.md#condiciones-las-del-pdf-viejo-t-04)) | Negocio | — | ⬜ |
| T-05 | Pedir los logos originales de LCM en PNG con fondo transparente (los del repo están recortados del manual de marca) | Negocio | — | ⬜ |
| T-06 | Decidir quién usa hoy la app vieja, desde cuándo se deja de usar y si se borra o se archiva | Negocio | — | ⬜ |
| T-08 | Confirmar que el operario puede corregir a mano el peso propuesto (por aprovechamiento de chapa) y si hay que guardar el motivo | Negocio | — | ⬜ |
| T-09 | Qué hacer si el artículo no tiene `UltimoPrecio` (63 de los 149 chaperos): propuesta, pedir el €/kg a mano con aviso | Negocio | — | ⬜ |

## Fase 0 · Preparación

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-10 | Crear las copias de prueba (`TABLA LASER PRUEBA`, `PRESUPUESTOS TABLA LASER PRUEBA`, `horas PRUEBA`, `ENTRADAS ALMACEN PRUEBA` con los lookups) y sus columnas nuevas con `scripts/02-Columnas-Laser.ps1` | Desarrollo | — | ⬜ |
| T-11 | Crear `LASER PERMISOS` (y su copia de prueba) y cargar las cuentas | Desarrollo | T-02 | ⬜ |
| T-12 | Probar desde Power Apps el Patch a `horas PRUEBA` (lookups `NOMBRE` y `DOSSIER`; Studio puede pedir el nombre visible `'JOB NUMBER'`) y documentar la fórmula que funcione | Desarrollo | T-10 | ⬜ |
| T-13 | Añadir las columnas nuevas a las listas reales (`02-Columnas-Laser.ps1 -Destino Real -Confirmar`) | Desarrollo | V-F0 | ⬜ |

## Fase 1 · Trabajos de corte

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-20 | `App.Formulas.fx` (constantes, `nfMaterialesLaser`, colores LCM, permisos) y `Generar-Formulas.ps1` para la versión `.es.fx` | Desarrollo | T-03 | ⬜ |
| T-21 | `scrTrabajos`: lista, filtros y cabecera LCM | Desarrollo | T-20 | ⬜ |
| T-22 | `scrTrabajo`: formulario, selector de Job, artículo y operario, y panel de precio en vivo | Desarrollo | T-20 | ⬜ |
| T-23 | `scrTrabajo`: guardar (trabajo, corte, material y horas), corregir y borrar | Desarrollo | T-12, T-22 | ⬜ |

## Fase 2 · Adjuntos

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-30 | Adjuntos del PDF de la máquina en `scrTrabajo` (formulario con control de adjuntos sobre TABLA LASER) y el clip en la lista | Desarrollo | T-23 | ⬜ |

## Fase 3 · Presupuestos

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-40 | `scrPresupuestos` y `scrPresupuesto`: alta, edición, cálculo y cancelar | Desarrollo | T-22 | ⬜ |
| T-41 | Aceptar: abrir `scrTrabajo` con los datos copiados y pasar a ACEPTADO al guardar | Desarrollo | T-23, T-40 | ⬜ |

## Fase 4 · PDF

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-07 | Decidir la cuenta que ejecuta el flujo `LaserPDF` y la carpeta de OneDrive donde se guardan los PDF (propuesta: `Presupuestos Laser` en el OneDrive de workshop) | Negocio | — | ⬜ |
| T-50 | Montar el flujo `LaserPDF` siguiendo [pdf/flujo-LaserPDF.md](../pdf/flujo-LaserPDF.md) | Desarrollo | T-07 | ⬜ |
| T-51 | HTML del PDF en `scrPresupuesto` (`nfTextosPDF`, `nfCssPDF`, `nfLogoPDF`) | Desarrollo | T-04, T-05, T-40 | ⬜ |

## Fase 5 · Piloto y puesta en marcha

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-60 | Piloto: una semana registrando los cortes reales en la app nueva, contra las listas reales, y revisión diaria de ENTRADAS ALMACEN y `horas` | Operario, Desarrollo | T-13, T-30, V-F1 | ⬜ |
| T-61 | Formación del operario y de administración (guía de una página) | Desarrollo | T-60 | ⬜ |
| T-62 | Retirar la app vieja | Negocio | T-06, T-60 | ⬜ |

## Verificación

| ID | Tarea | Responsable | Depende de | Estado |
|---|---|---|---|---|
| T-70 | Ejecutar las pruebas de las fases 0 y 1 ([verificacion.md](verificacion.md)) en las copias de prueba | Desarrollo | T-23 | ⬜ |
| T-71 | Ejecutar las pruebas de las fases 2 a 4 | Desarrollo, Operario | T-30, T-41, T-51 | ⬜ |
