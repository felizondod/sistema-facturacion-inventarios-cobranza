# Modelo de Datos Lógico — Etapa 1 (MVP Comercializable)

## 1. Principios de Diseño
* **Precisión financiera:** Todos los campos monetarios y cantidades (`precio_unitario`, `subtotal`, `descuento`, `impuestos_trasladados`, `impuestos_retenidos`, `total`, `saldo_pendiente`, `monto_total`, `monto_aplicado`, `saldo_no_aplicado`) usan tipo `Decimal` exacto (nunca punto flotante).
* **Multi-empresa / Multi-sucursal silencioso:** Todos los documentos y catálogos clave contemplan `empresa_id` y `sucursal_id` para aislar operaciones y folios. Si el cliente solo opera una empresa y una sucursal, la interfaz oculta estos selectores y los asigna en segundo plano.
* **Configuración sin fricción:** Funciones avanzadas como listas de precios (`modo_precios`) o retenciones solo se activan cuando la operación lo requiere; por defecto el sistema opera con `PRECIO_BASE` e impuestos trasladados básicos.
* **Trazabilidad documental:** Una factura puede nacer directa o consolidando remisiones (completas por defecto o parciales por renglón en casos excepcionales), conservando el vínculo con cada renglón de origen.
* **Extensibilidad modular:** Las llaves y estados están preparados para integrar inventarios/kardex, compras, cuentas por pagar y Power BI en etapas posteriores (12–18 meses) sin reestructurar el núcleo.

## 2. Configuración y Entidades Base

### `empresa`
* `id` (PK)
* `razon_social`
* `nombre_comercial` (opcional)
* `rfc` (único)
* `regimen_fiscal` (opcional en MVP)
* `codigo_postal` (opcional en MVP)
* `activo` (booleano)

### `sucursal`
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `clave` (única por empresa, ej. `MATRIZ`)
* `nombre`
* `direccion` (opcional)
* `activo` (booleano)

### `configuracion_comercial`
* `id` (PK)
* `empresa_id` (FK -> `empresa`, único)
* `modo_precios` (`PRECIO_BASE` | `LISTAS`) — default: `PRECIO_BASE`
* `permite_saldo_libre_cxc` (booleano) — default: `false` (controla si se permiten notas de crédito sin factura/remisión origen)

## 3. Catálogos Base

### `impuesto`
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `clave` (única por empresa, ej. `IVA16`, `IVA0`, `EXENTO`, `RET_ISR`, `RET_IVA`, `IEPS`)
* `nombre`
* `naturaleza` (`TRASLADO` | `RETENCION`)
* `tipo_impuesto` (`IVA` | `ISR` | `IEPS` | `LOCAL` | `EXENTO`)
* `tasa` (`Decimal`, ej. `0.1600`, `0.0000`)
* `activo` (booleano)

### `lista_precio` *(solo visible si `modo_precios = 'LISTAS'`)*
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `clave` (única por empresa)
* `nombre` (ej. `MOSTRADOR`, `MAYOREO`, `DISTRIBUIDOR`)
* `activo` (booleano)

### `producto_precio` *(solo visible si `modo_precios = 'LISTAS'`)*
* `id` (PK)
* `lista_precio_id` (FK -> `lista_precio`)
* `producto_servicio_id` (FK -> `producto_servicio`)
* `precio` (`Decimal`)

### `cliente`
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `clave` (única por empresa)
* `razon_social`
* `nombre_comercial` (opcional)
* `rfc`
* `codigo_postal` (opcional)
* `regimen_fiscal` (opcional)
* `email`, `telefono`, `direccion`
* `condicion_pago` (`CONTADO` | `CREDITO`)
* `dias_credito` (entero, `0` si es contado)
* `limite_credito` (`Decimal`)
* `lista_precio_id` (FK -> `lista_precio`, opcional)
* `activo` (booleano)

### `producto_servicio`
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `clave` (SKU único por empresa)
* `descripcion`
* `tipo` (`PRODUCTO` | `SERVICIO`)
* `unidad_medida` (ej. `PZA`, `KG`, `SERV`)
* `precio_base` (`Decimal` — precio antes de impuestos)
* `impuesto_id` (FK -> `impuesto` — impuesto principal por defecto)
* `activo` (booleano)

## 4. Operación Comercial (Remisiones, Facturas y Ajustes)

### `remision`
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `sucursal_id` (FK -> `sucursal`)
* `folio` (único por empresa/serie)
* `fecha`
* `cliente_id` (FK -> `cliente`)
* `estado` (`PENDIENTE_FACTURAR` | `PARCIALMENTE_FACTURADA` | `FACTURADA` | `CANCELADA`)
* `subtotal`, `descuento`, `impuestos_trasladados`, `impuestos_retenidos`, `total` (`Decimal`)
* `observaciones`

### `remision_detalle`
* `id` (PK)
* `remision_id` (FK -> `remision`)
* `producto_servicio_id` (FK -> `producto_servicio`)
* `descripcion`
* `cantidad` (`Decimal`)
* `cantidad_facturada` (`Decimal`, default `0`; regla por renglón: `cantidad_facturada <= cantidad`)
* `precio_unitario` (`Decimal` — congelado al emitir)
* `descuento` (`Decimal`)
* `impuestos_trasladados` (`Decimal`)
* `impuestos_retenidos` (`Decimal`)
* `importe_total` (`Decimal`)

### `factura`
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `sucursal_id` (FK -> `sucursal`)
* `folio` (único por empresa/serie)
* `fecha_emision`
* `fecha_vencimiento`
* `cliente_id` (FK -> `cliente`)
* `condicion_pago` (`CONTADO` | `CREDITO`)
* `estado` (`BORRADOR` | `EMITIDA` | `CANCELADA`)
* `subtotal`, `descuento`, `impuestos_trasladados`, `impuestos_retenidos`, `total` (`Decimal`)
* `saldo_pendiente` (`Decimal` — `total` menos pagos y notas de crédito aplicadas, más notas de cargo)
* `observaciones`

> **Fórmula de total:** `total = subtotal - descuento + impuestos_trasladados - impuestos_retenidos`

### `factura_detalle`
* `id` (PK)
* `factura_id` (FK -> `factura`)
* `remision_detalle_id` (FK -> `remision_detalle`, opcional; trazabilidad si proviene de remisión)
* `producto_servicio_id` (FK -> `producto_servicio`)
* `descripcion`
* `cantidad` (`Decimal`)
* `precio_unitario` (`Decimal` — congelado al emitir)
* `descuento` (`Decimal`)
* `impuestos_trasladados` (`Decimal`)
* `impuestos_retenidos` (`Decimal`)
* `importe_total` (`Decimal`)

### `ajuste_cxc` (Notas de Crédito y Notas de Cargo)
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `sucursal_id` (FK -> `sucursal`)
* `tipo` (`NOTA_CREDITO` | `NOTA_CARGO`)
* `folio` (único por empresa/serie)
* `fecha`
* `cliente_id` (FK -> `cliente`)
* `factura_id` (FK -> `factura`, opcional; documento origen principal)
* `remision_id` (FK -> `remision`, opcional; si el ajuste nace sobre una remisión)
* `motivo`
* `estado` (`BORRADOR` | `APLICADA` | `CANCELADA`)
* `subtotal`, `impuestos_trasladados`, `impuestos_retenidos`, `total` (`Decimal`)

> **Nota de diseño (MVP):** En pantalla el flujo principal vincula el ajuste a una `factura` o a una `remision`. Dejar ambos vacíos (saldo a favor libre) queda previsto en el modelo solo para casos autorizados; la tabla `aplicacion_ajuste` (cruce múltiple) se difiere a una etapa posterior si el negocio lo exige.

### `ajuste_cxc_detalle`
* `id` (PK)
* `ajuste_cxc_id` (FK -> `ajuste_cxc`)
* `producto_servicio_id` (FK -> `producto_servicio`, opcional)
* `descripcion`
* `cantidad` (`Decimal`)
* `precio_unitario` (`Decimal`)
* `impuestos_trasladados` (`Decimal`)
* `impuestos_retenidos` (`Decimal`)
* `importe_total` (`Decimal`)

## 5. Cuentas por Cobrar (Cobranza — Encabezado/Detalle)

### `pago_cxc` (Encabezado: recibo del dinero recibido)
* `id` (PK)
* `empresa_id` (FK -> `empresa`)
* `sucursal_id` (FK -> `sucursal`)
* `folio` (único por empresa/serie)
* `fecha_pago`
* `cliente_id` (FK -> `cliente`)
* `tipo_ingreso` (`COBRANZA_FACTURA` | `ANTICIPO_PEDIDO` | `SALDO_A_FAVOR`) — default: `COBRANZA_FACTURA`
* `forma_pago` (`EFECTIVO` | `TRANSFERENCIA` | `TARJETA` | `CHEQUE` | `OTRO`)
* `referencia` (número de operación o autorización)
* `monto_total` (`Decimal`)
* `saldo_no_aplicado` (`Decimal` — dinero disponible para aplicar después a facturas nuevas)
* `estado` (`APLICADO` | `PARCIALMENTE_APLICADO` | `SIN_APLICAR` | `CANCELADO`)

### `aplicacion_pago` (Detalle: cruce recibo ↔ factura)
* `id` (PK)
* `pago_cxc_id` (FK -> `pago_cxc`)
* `factura_id` (FK -> `factura`)
* `monto_aplicado` (`Decimal`)