\# Reglas de Negocio — Etapa 1 (MVP Comercializable)



\## 1. Alcance de la Etapa 1 (MVP)

\* \*\*Núcleo incluido:\*\* Catálogos base (Clientes, Productos/Servicios, Impuestos), Operación comercial (Notas de remisión, Facturas —directas o consolidadas desde remisiones— y ajustes básicos como Notas de Crédito y Notas de Cargo), Cuentas por Cobrar (cargos, pagos/abonos, saldos y antigüedad básica) y Panel operativo básico.

\* \*\*Alcance diferido (12 a 18 meses, modular):\*\* Inventario avanzado/almacenes/kardex/costeo, compras y cuentas por pagar, integración directa con TPV o lector de código de barras y analítica ejecutiva en Power BI.



\## 2. Catálogos Base

\* \*\*Clientes:\*\* Clave, razón social o nombre comercial, RFC/identificador fiscal, datos de contacto, condición de pago (`Contado` o `Crédito`), días de crédito y límite de crédito autorizado.

\* \*\*Productos / Servicios:\*\* Clave/SKU, nombre o descripción, tipo (`Producto` o `Servicio`), unidad de medida, precio unitario base y regla/tasa de impuesto por defecto.

\* \*\*Impuestos:\*\* Catálogo configurable (por ejemplo, IVA 16 %, tasa 0 %, exento) para calcular impuestos de forma uniforme.



\## 3. Remisiones, Facturación y Ajustes Comerciales

\* \*\*Notas de remisión:\*\* Registran entregas o servicios prestados con folio, fecha, cliente y partidas. Manejan estados (`Pendiente de facturar`, `Facturada`, `Cancelada`) para evitar doble facturación y permitir consolidar varias remisiones en una factura.

\* \*\*Facturas:\*\* Pueden emitirse de forma directa o consolidando remisiones pendientes de un cliente (por ejemplo, al cierre semanal o mensual, seleccionando o capturando las remisiones a incluir). Sus estados son `Borrador`, `Emitida` y `Cancelada`.

\* \*\*Cálculo monetario:\*\* Todos los importes, subtotales, descuentos, impuestos y totales se calculan con aritmética decimal exacta (`Decimal`), redondeando importes a 2 decimales y precios unitarios según la regla definida.

\* \*\*Notas de Crédito (NC) y Notas de Cargo (ND):\*\*

&#x20; \* La \*\*Nota de Crédito\*\* reduce el saldo por cobrar del cliente (por bonificación, descuento posterior o ajuste comercial acordado) y puede ligarse a una factura de origen.

&#x20; \* La \*\*Nota de Cargo\*\* aumenta el saldo por cobrar del cliente (por cargos adicionales posteriores a la factura, fletes extra o ajustes acordados) y puede ligarse a la factura o cuenta correspondiente.



\## 4. Cuentas por Cobrar (Cobranza) y Panel Operativo

\* \*\*Total vs. Saldo pendiente:\*\* La factura conserva su `total` emitido; su `saldo\_pendiente` refleja cuánto falta por cobrar descontando pagos aplicados y notas de crédito, y sumando notas de cargo.

\* \*\*Crédito y vencimientos:\*\* Al emitir a crédito se genera el compromiso de pago con fecha de vencimiento según los días acordados, respetando el límite de crédito del cliente. Se registran abonos o pagos totales/parciales con fecha, monto, método y referencia.

\* \*\*Antigüedad de saldos y panel básico:\*\* Clasificación de cartera en \*Por vencer\*, \*1–30 días\*, \*31–60 días\*, \*61–90 días\* y \*Más de 90 días\*. El panel operativo muestra ventas emitidas, remisiones pendientes de facturar, cobranza registrada y cartera total (vigente vs. vencida).

