# Plan de lanzamiento

Plan por fases para sustituir la app láser. Cada fase termina con sus pruebas de [verificacion.md](verificacion.md) en verde. Las tareas concretas están en [tareas.md](tareas.md).

| Fase | Entrega | Tamaño | ¿Toca datos reales? |
|---|---|---|---|
| 0 · Preparación | Copias de prueba, columnas nuevas, `LASER PERMISOS`, Patch a `horas` probado | S | Solo al final (columnas, T-13) |
| 1 · Trabajos de corte | Registrar, calcular, guardar con sus movimientos, corregir y borrar | L | No (copias de prueba) |
| 2 · Adjuntos | PDF de la máquina en el trabajo | S | No |
| 3 · Presupuestos | Presupuestos, aceptar → trabajo, cancelar | M | No |
| 4 · PDF | Flujo `LaserPDF` y PDF ES/EN con la imagen de LCM | M | No |
| 5 · Piloto | Una semana con cortes reales; retirar la app vieja | M | **Sí** |

```mermaid
flowchart LR
    F0[0 · Preparación] --> F1[1 · Trabajos]
    F1 --> F2[2 · Adjuntos]
    F1 --> F3[3 · Presupuestos]
    F3 --> F4[4 · PDF]
    F2 --> F5[5 · Piloto]
    F4 --> F5
```

## Fase 0 · Preparación

- Copias de prueba con los mismos nombres internos (T-10): trabajos y presupuestos con las columnas nuevas; `ENTRADAS ALMACEN PRUEBA` y `horas PRUEBA` vacías, con las columnas que escribe la app y lookups a las listas reales (PROYECTOS, PROVEEDORES, ARTICULOS ALMACEN, PRECIOS HORAS).
- `LASER PERMISOS` (T-11).
- Prueba del Patch a `horas` (T-12): es lo único que ninguna app escribe todavía.
- **Salida:** V-F0 en verde; después, columnas en las listas reales (T-13). Añadir columnas no afecta a la app vieja.

## Fase 1 · Trabajos de corte

- `App.Formulas.fx` con las constantes, las equivalencias y el tema LCM (T-20).
- `scrTrabajos` y `scrTrabajo` (T-21 a T-23). La app apunta a las listas de prueba: el cambio a las reales es cambiar los orígenes de datos.
- **Salida:** V-CAL, V-MOV, V-EDI y V-PER en verde; los casos CA-1 a CA-13 cuadran al céntimo.

## Fase 2 · Adjuntos

- Control de adjuntos en `scrTrabajo` (T-30).
- **Salida:** V-ADJ en verde.

## Fase 3 · Presupuestos

- Pantallas de presupuesto y conversión a trabajo (T-40, T-41).
- **Salida:** V-PRE en verde.

## Fase 4 · PDF

- Flujo `LaserPDF` y HTML ES/EN (T-07, T-50, T-51).
- **Salida:** V-PDF en verde; negocio da el visto bueno al PDF.

## Fase 5 · Piloto y puesta en marcha

- La app apunta a las listas reales. Una semana de cortes reales con revisión diaria de los movimientos (T-60).
- Formación (T-61) y retirada de la app vieja (T-62).
- **Salida:** una semana sin diferencias entre los trabajos y sus movimientos.

## Riesgos

| Riesgo | Efecto | Medida |
|---|---|---|
| El Patch a `horas` no funciona con los lookups | No se registran las horas | Se prueba en la fase 0 (T-12) antes de construir nada |
| Las dos apps escriben a la vez durante el piloto | Movimientos duplicados | Fecha de corte clara: desde el piloto, solo la app nueva (T-06) |
| Un guardado se corta a medias | Trabajo sin alguno de sus movimientos | Guardado idempotente: volver a guardar completa lo que falta ([modelo-datos.md](modelo-datos.md#guardar-un-trabajo-scrtrabajo)) |
| Artículos de chaperos mal clasificados o sin precio | No se encuentra el artículo o el material sale a 0 € | Aviso en la app y revisión de chaperos con administración (T-09) |
| Las tarifas cambian | Trabajos antiguos alterados | La tarifa aplicada se guarda en cada trabajo (RN-1) |
| ENTRADAS ALMACEN y `horas` son compartidas | Romper App Taller o App Control Stock | Solo se crean, actualizan o borran filas propias, por ID; nunca columnas |
