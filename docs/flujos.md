# Flujos y navegación

Procesos de la App Laser, estados del presupuesto y pantallas. Las reglas están en [requisitos.md](requisitos.md) y las fórmulas en [modelo-datos.md](modelo-datos.md).

## 1. Registrar un corte (CU-1, CU-2)

```mermaid
flowchart TD
    A[Nuevo trabajo] --> B{Tipo de cliente}
    B -->|INTERNO| C[Elegir Job ABIERTO]
    B -->|ASTILLEROS| D[Job LASER · margen 10 % fijo]
    B -->|EXTERNO| E[Job LASER · nombre del cliente en BARCO]
    C --> F[Material y grosor → tarifa]
    D --> F
    E --> F
    F --> G{¿Material Synergy?}
    G -->|SI| H[Elegir artículo de chaperos · largo, ancho, unidades → peso · margen]
    G -->|NO| I[Solo corte]
    H --> J[Longitud de corte, operario, tiempo, extras]
    I --> J
    J --> K[Precio en vivo: corte, material, total]
    K --> L[Guardar]
    L --> M[TABLA LASER]
    M --> N[Corte → ENTRADAS ALMACEN]
    M --> O[Material → ENTRADAS ALMACEN]
    M --> P[Horas → horas · Job LASER]
    M --> Q[Adjuntar PDF de la máquina]
```

1. El operario elige el tipo de cliente. Para INTERNO busca el Job entre los `ABIERTO` (por número o QW). Para ASTILLEROS y EXTERNO el Job es `LASER` y no se pide.
2. Elige material y grosor. La app muestra la tarifa y, si usa la de un grosor superior, el aviso.
3. Si el material es de Synergy, la app filtra los chaperos y propone el artículo (o lo elige el operario). Con largo, ancho y unidades calcula el peso, que no se puede cambiar (D-28). Muestra el stock: si queda negativo, avisa pero deja guardar (como la app de stock).
4. Introduce la longitud de corte (la da el programa de la máquina), el tiempo, el operario (por defecto ANGEL M) y los extras.
5. El panel de precio muestra en vivo: corte bruto, descuento, mínimo, recargo, importe del corte, material, extras y total.
6. **Guardar** escribe el trabajo y sus tres movimientos (ver [Guardar un trabajo](modelo-datos.md#guardar-un-trabajo-scrtrabajo)). Después se habilita el **adjunto** del PDF de la máquina (D-16), que se guarda al instante en el trabajo.

**Avisos que dejan guardar:** grosor sin fila exacta, stock que quedará negativo, corte < 80 € (se cobra el mínimo).
**Errores que no dejan guardar:** sin tarifa (más de 25 mm), Material Synergy = SI sin artículo, margen fuera de 0–50 %, Job vacío en INTERNO, longitud o tiempo vacíos, Material Synergy = SI sin €/kg (D-25), usuario que no es encargado.

## 2. Corregir o borrar un trabajo (CU-4)

- Desde la lista se abre el trabajo. Si es de la app vieja (sin `IdCorteEA`) o está `FACTURADO`, se abre en solo lectura (D-21, D-13).
- Al guardar, se recalcula todo y se **actualizan** las mismas filas de corte, material y horas. Si cambia Material Synergy, se crea o se borra la salida de material.
- **Borrar** quita el trabajo y sus filas enlazadas, tras confirmar (RN-12).

## 3. Presupuesto (CU-5, CU-6, CU-7)

```mermaid
stateDiagram-v2
    [*] --> PENDIENTE: Nuevo
    PENDIENTE --> PENDIENTE: Editar · Imprimir PDF
    PENDIENTE --> ACEPTADO: Aceptar y guardar el trabajo
    PENDIENTE --> CANCELADO: Cancelar
    ACEPTADO --> [*]
    CANCELADO --> [*]
```

| Estado | Editable | Notas |
|---|---|---|
| PENDIENTE | Sí | Se imprime en ES o EN tantas veces como haga falta |
| ACEPTADO | No | Enlazado con su trabajo (`TrabajoCreado`) |
| CANCELADO | No | No crea trabajo |

**Aceptar** (D-15): abre `scrTrabajo` con los datos del presupuesto copiados (tipo de cliente, cliente, pedido, material, grosor, artículo, medidas, longitud, tiempo, margen, extras) y `PRESUPUESTO` = nº. El operario ajusta lo que haya cambiado en el corte real y guarda. Solo entonces el presupuesto pasa a ACEPTADO con `TrabajoCreado` = ID del trabajo. Si sale sin guardar, el presupuesto sigue PENDIENTE.

**Imprimir PDF** (D-17): la app monta el HTML con los textos del idioma y llama al flujo `LaserPDF`, que devuelve el enlace. La app lo guarda en `EnlacePDF` y lo abre en una pestaña nueva. Ver [formato-pdf.md](formato-pdf.md) y [pdf/flujo-LaserPDF.md](../pdf/flujo-LaserPDF.md).

## 4. Navegación

```mermaid
flowchart LR
    T[scrTrabajos<br/>lista y búsqueda] -->|Nuevo / abrir| TR[scrTrabajo<br/>alta, edición, adjuntos]
    T -->|Presupuestos| PS[scrPresupuestos<br/>lista]
    PS -->|Nuevo / abrir| P[scrPresupuesto<br/>cálculo, PDF, aceptar]
    P -->|Aceptar| TR
    TR --> T
    P --> PS
```

| Pantalla | Contenido |
|---|---|
| `scrTrabajos` (inicio) | Cabecera LCM, filtros (fecha, tipo de cliente, cliente, Job, material, facturado), galería con ID, fecha, cliente, material y grosor, total y clip si tiene adjunto. Botones Nuevo trabajo (solo encargados) y Presupuestos |
| `scrTrabajo` | Formulario en tres bloques (cliente y Job · material y corte · operario y extras), panel de precio y adjuntos |
| `scrPresupuestos` | Galería con nº, fecha, cliente, material, total y estado; filtro por estado |
| `scrPresupuesto` | Mismos bloques que el trabajo sin operario, idioma, botones Guardar, PDF, Aceptar y Cancelar |

Al arrancar (`App.OnStart` o `OnVisible` de `scrTrabajos`): permisos, `colTarifas`, `colChaperos`, `colMateriales`, `colTrabajadores` (filtro D-12 de la app de stock), Job LASER y artículo LASER. Quien no está en `ENCARGADOS TALLER` entra en modo consulta: no ve Nuevo, Guardar, Borrar, Aceptar ni Cancelar (D-22).
