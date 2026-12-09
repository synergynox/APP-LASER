# Decisiones

Decisiones tomadas en el diseño de la App Laser. Las preguntas abiertas están en [tareas.md](tareas.md).

## Decisiones tomadas

| Nº | Fecha | Decisión | Motivo |
|---|---|---|---|
| D-1 | 2026-12-09 | Se **rehace** la app láser y se siguen usando las listas existentes: `TABLA LASER` (606 trabajos), `PRESUPUESTOS TABLA LASER` y `TABLA PRECIOS CORTE LASER`. Solo se **añaden** columnas | Conserva el histórico y lo que ya leen otros (facturación) |
| D-2 | 2026-12-09 | Repo propio (`APP LASER`) con el estilo de `prueba-presupuesto` y `APP CONTROL STOCK`: docs con IDs, YAML para pegar en Studio, `App.Formulas.fx` con versión `.es.fx` generada, scripts PnP que simulan sin `-Confirmar` | Mismo método que ya funciona en las otras apps |
| D-3 | 2026-12-09 | Imagen corporativa de **Laser Cut Mallorca** (manual de marca de junio de 2026), no la turquesa de Synergy, en la app y en el PDF | La láser se vende con su propia marca |
| D-4 | 2026-12-09 | ~~Permisos con una lista nueva `LASER PERMISOS`~~. **Sustituida por D-22** | — |
| D-5 | 2026-12-09 | La **longitud de corte** es la total del plano y no se multiplica por las unidades | Así calcula la app actual (comprobado con los trabajos 606, 612 y 618) |
| D-6 | 2026-12-09 | Tarifa: `ACERO NAVAL` usa su fila y el resto de materiales `OTROS`. Grosor sin fila: el **superior más cercano**, con aviso; más de 25 mm, sin tarifa | La tabla solo tiene esos dos materiales; así lo hace la app actual |
| D-7 | 2026-12-09 | Orden del precio del corte: −20 % sobre todo el corte si pasa de 15.000 mm → mínimo 80 € → +10 € por cada **media hora empezada** por encima de 1 h | Decidido por negocio |
| D-8 | 2026-12-09 | El artículo de stock se elige de una **lista filtrada** de chaperos por material y grosor; si hay uno, se elige solo | Material + grosor no da un código único (inox 2 mm: pulida, satinada, perforada…) |
| D-9 | 2026-12-09 | El material se valora al **último precio de compra** (`UltimoPrecio` de ARTICULOS ALMACEN), no al precio medio de la app de stock | Decidido por negocio; es lo que usa la app actual |
| D-10 | 2026-12-09 | Los **extras** solo suman al total del trabajo; no crean fila en ENTRADAS ALMACEN | El detalle lo lleva administración |
| D-11 | 2026-12-09 | INTERNO: corte y material al Job elegido (solo `ABIERTO`). ASTILLEROS y EXTERNO: al Job `LASER`. Las **horas siempre a `LASER`** | Decidido por negocio; las horas de la máquina se controlan juntas |
| D-12 | 2026-12-09 | Un **operario por trabajo**, elegido entre los activos (`PARTES TRABAJO`, sin `BAJA`), por defecto ANGEL M. Tipo de hora `n`, editable | Igual que la app de stock (su D-30) |
| D-13 | 2026-12-09 | Al corregir un trabajo, la app **actualiza** sus filas enlazadas (guarda sus IDs en columnas nuevas) en lugar de crear otras. No se corrige ni se borra un trabajo `FACTURADO` | Evita movimientos duplicados en listas compartidas |
| D-14 | 2026-12-09 | Presupuesto de **un solo corte**. Estados PENDIENTE → ACEPTADO o CANCELADO (los que ya tiene la lista). El número es el `ID` | Decidido por negocio; continúa la numeración actual (49…72) |
| D-15 | 2026-12-09 | Al aceptar, la app abre el trabajo con los datos del presupuesto; el presupuesto pasa a ACEPTADO **cuando se guarda el trabajo** | El corte real (longitud, tiempo, peso) puede variar; así no quedan trabajos a medias |
| D-16 | 2026-12-09 | El PDF de la máquina se guarda como **adjunto** de la fila de TABLA LASER (control de adjuntos del formulario, conector estándar). Puede haber varios | La lista ya tiene los adjuntos activados; no hace falta flujo |
| D-17 | 2026-12-09 | PDF del presupuesto con el método de `prueba-presupuesto`: la app monta el HTML y el flujo `LaserPDF` lo convierte con OneDrive. Mismos campos que el PDF actual, en ES o EN | Solo conectores estándar; método ya probado |
| D-18 | 2026-12-09 | El tipo de cliente se escribe en mayúsculas en `Title` (`INTERNO`, `ASTILLEROS`, `EXTERNO`). Las búsquedas no distinguen mayúsculas | En los trabajos antiguos aparece `astilleros` en minúsculas |
| D-19 | 2026-12-09 | La app no recalcula ni corrige los trabajos y presupuestos antiguos. El total ×10 de los PDF viejos queda documentado como error de la app anterior | El total de SharePoint (`Campo11`) es correcto; solo fallaba el PDF |
| D-20 | 2026-12-09 | Los importes se guardan redondeados a 2 decimales y los kg a 3 | La app vieja guardaba 5 decimales (`180,40946`); el movimiento y el PDF tienen que cuadrar al céntimo |
| D-21 | 2026-12-09 | Los trabajos de la app vieja (sin `IdCorteEA`) se consultan pero no se editan desde la app nueva | No se sabe con seguridad qué filas de ENTRADAS ALMACEN y `horas` les corresponden; editarlos crearía duplicados |
| D-22 | 2026-12-09 | Permisos con la lista existente **`ENCARGADOS TALLER`** (la de App Taller): quien está en ella registra, corrige y presupuesta; **el resto de usuarios solo consulta** e imprime. No se crea lista de permisos propia | Decidido por negocio; los mismos encargados que en App Taller |
| D-23 | 2026-12-09 | El operario por defecto es **`ANGEL M`** (`NOMBRE` de PRECIOS HORAS) | Confirmado por negocio |
| D-24 | 2026-12-09 | Se validan las equivalencias de material de [modelo-datos.md](modelo-datos.md#equivalencias-de-material-nfmaterialeslaser): `ALUMINIO 6083` es aluminio 6082 y BRONCE no tiene chapa en chaperos (solo con Material Synergy = NO) | Validado por negocio |
| D-25 | 2026-12-09 | Si el artículo no tiene `UltimoPrecio`, la app pide el €/kg a mano, con aviso, y no deja guardar sin él | Validado por negocio; 63 de los 149 chaperos no tienen precio |
| D-26 | 2026-12-09 | Logo principal: el PNG original con fondo transparente que aportó negocio (`logo-lcm.png`). Vale para el PDF (fondo blanco) y para la cabecera de la app (navy). Sustituye a los logos de texto recortados del manual | Logo original en alta resolución |
| D-27 | 2026-12-09 | La app vieja la usa solo el operario. Empezará a usar la nueva en la **prueba final** (piloto) y entonces se da de baja la antigua: desde ese día solo escribe la nueva | Decidido por negocio; evita que las dos apps escriban a la vez |
| D-28 | 2026-12-09 | El **peso no se puede cambiar**: la app lo calcula con largo, ancho, grosor, peso específico y unidades, y la casilla es de solo lectura | Decidido por negocio |
| D-29 | 2026-12-09 | Logo con símbolo (`logo-lcm-completo.png`) e icono (`icono-lcm.png`) de los PNG originales con fondo transparente que aportó negocio. Sustituyen a los recortes del manual sobre fondo oscuro | Originales en alta resolución |

## Puntos abiertos

Están en [tareas.md](tareas.md#a-decisiones-y-material-bloquean-el-arranque).
