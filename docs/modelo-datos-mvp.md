\# Modelo de Datos Lógico — Etapa 1 (MVP Comercializable)



\## 1. Principios de Diseño

\* \*\*Precisión financiera:\*\* Todos los campos de dinero (`precio\_unitario`, `subtotal`, `descuento`, `impuestos`, `total`, `saldo\_pendiente`, `monto`) usan tipo `Decimal` exacto (nunca punto flotante).

\* \*\*Trazabilidad documental:\*\* Una factura puede nacer directa o consolidando una o varias remisiones pendientes, conservando el vínculo con cada remisión origen.

\* \*\*Extensibilidad modular:\*\* Las llaves y estados están preparados para integrar inventarios/kardex, compras, cuentas por pagar y Power BI en etapas posteriores sin reestructurar el núcleo.



\## 2. Catálogos Base



\### `impuesto`

\* `id` (PK)

\* `clave` (única, ej. `IVA16`, `IVA0`, `EXENTO`)

\* `nombre`

\* `tasa` (`Decimal`, ej. `0.1600`, `0.0000`)

\* `activo` (booleano)



\### `cliente`

\* `id` (PK)

\* `clave` (única)

\* `razon\_social`

\* `nombre\_comercial` (opcional)

\* `rfc`

\* `email`, `telefono`, `direccion`

\* `condicion\_pago` (`CONTADO` | `CREDITO`)

\* `dias\_credito` (entero, `0` si es contado)

\* `limite\_credito` (`Decimal`)

\* `activo` (booleano)



\### `producto\_servicio`

\* `id` (PK)

\* `clave` (SKU único)

\* `descripcion`

\* `tipo` (`PRODUCTO` | `SERVICIO`)

\* `unidad\_medida` (ej. `PZA`, `KG`, `SERV`)

\* `precio\_base` (`Decimal`)

\* `impuesto\_id` (FK -> `impuesto`)

\* `activo` (booleano)



\## 3. Operación Comercial (Remisiones, Facturas y Ajustes)



\### `remision`

\* `id` (PK)

\* `folio` (único)

\* `fecha`

\* `cliente\_id` (FK -> `cliente`)

\* `estado` (`PENDIENTE\_FACTURAR` | `FACTURADA` | `CANCELADA`)

\* `factura\_id` (FK -> `factura`, opcional; se llena al consolidarse en factura)

\* `subtotal`, `descuento`, `impuestos`, `total` (`Decimal`)

\* `observaciones`



\### `remision\_detalle`

\* `id` (PK)

\* `remision\_id` (FK -> `remision`)

\* `producto\_servicio\_id` (FK -> `producto\_servicio`)

\* `descripcion`

\* `cantidad` (`Decimal`)

\* `precio\_unitario` (`Decimal`)

\* `descuento` (`Decimal`)

\* `impuesto\_id` (FK -> `impuesto`)

\* `impuesto\_monto` (`Decimal`)

\* `importe\_total` (`Decimal`)



\### `factura`

\* `id` (PK)

\* `folio` (único)

\* `fecha\_emision`

\* `fecha\_vencimiento`

\* `cliente\_id` (FK -> `cliente`)

\* `condicion\_pago` (`CONTADO` | `CREDITO`)

\* `estado` (`BORRADOR` | `EMITIDA` | `CANCELADA`)

\* `subtotal`, `descuento`, `impuestos`, `total` (`Decimal`)

\* `saldo\_pendiente` (`Decimal` — refleja `total` menos pagos y notas de crédito aplicadas, más notas de cargo)

\* `observaciones`



\### `factura\_detalle`

\* `id` (PK)

\* `factura\_id` (FK -> `factura`)

\* `remision\_detalle\_id` (FK -> `remision\_detalle`, opcional; trazabilidad si proviene de remisión)

\* `producto\_servicio\_id` (FK -> `producto\_servicio`)

\* `descripcion`

\* `cantidad` (`Decimal`)

\* `precio\_unitario` (`Decimal`)

\* `descuento` (`Decimal`)

\* `impuesto\_id` (FK -> `impuesto`)

\* `impuesto\_monto` (`Decimal`)

\* `importe\_total` (`Decimal`)



\### `ajuste\_cxc` (Notas de Crédito y Notas de Cargo)

\* `id` (PK)

\* `tipo` (`NOTA\_CREDITO` | `NOTA\_CARGO`)

\* `folio` (único)

\* `fecha`

\* `cliente\_id` (FK -> `cliente`)

\* `factura\_id` (FK -> `factura`, opcional; documento de origen al que afecta)

\* `motivo`

\* `estado` (`BORRADOR` | `APLICADA` | `CANCELADA`)

\* `subtotal`, `impuestos`, `total` (`Decimal`)



\### `ajuste\_cxc\_detalle`

\* `id` (PK)

\* `ajuste\_cxc\_id` (FK -> `ajuste\_cxc`)

\* `producto\_servicio\_id` (FK -> `producto\_servicio`, opcional)

\* `descripcion`

\* `cantidad` (`Decimal`)

\* `precio\_unitario` (`Decimal`)

\* `impuesto\_id` (FK -> `impuesto`)

\* `impuesto\_monto` (`Decimal`)

\* `importe\_total` (`Decimal`)



\## 4. Cuentas por Cobrar (Cobranza)



\### `pago\_cxc`

\* `id` (PK)

\* `folio` (único)

\* `fecha\_pago`

\* `cliente\_id` (FK -> `cliente`)

\* `forma\_pago` (`EFECTIVO` | `TRANSFERENCIA` | `TARJETA` | `CHEQUE` | `OTRO`)

\* `referencia` (número de operación o autorización)

\* `monto\_total` (`Decimal`)

\* `estado` (`APLICADO` | `CANCELADO`)



\### `aplicacion\_pago`

\* `id` (PK)

\* `pago\_cxc\_id` (FK -> `pago\_cxc`)

\* `factura\_id` (FK -> `factura`)

\* `monto\_aplicado` (`Decimal`)

