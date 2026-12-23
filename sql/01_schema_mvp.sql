-- Esquema base Etapa 1 (MVP Comercializable) - PostgreSQL
-- Alcance: Configuracion, Catalogos base, Remisiones, Facturacion, Ajustes CxC y Cobranza.

BEGIN;

CREATE TABLE empresa (
    id BIGSERIAL PRIMARY KEY,
    razon_social VARCHAR(180) NOT NULL,
    nombre_comercial VARCHAR(180),
    rfc VARCHAR(13) NOT NULL UNIQUE,
    regimen_fiscal VARCHAR(10),
    codigo_postal VARCHAR(10),
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE sucursal (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    clave VARCHAR(30) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(250),
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (empresa_id, clave)
);

CREATE TABLE configuracion_comercial (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL UNIQUE REFERENCES empresa(id),
    modo_precios VARCHAR(20) NOT NULL DEFAULT 'PRECIO_BASE'
        CHECK (modo_precios IN ('PRECIO_BASE', 'LISTAS')),
    permite_saldo_libre_cxc BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE impuesto (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    clave VARCHAR(30) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    naturaleza VARCHAR(15) NOT NULL CHECK (naturaleza IN ('TRASLADO', 'RETENCION')),
    tipo_impuesto VARCHAR(15) NOT NULL CHECK (tipo_impuesto IN ('IVA', 'ISR', 'IEPS', 'LOCAL', 'EXENTO')),
    tasa NUMERIC(7, 4) NOT NULL DEFAULT 0.0000 CHECK (tasa >= 0),
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (empresa_id, clave)
);

CREATE TABLE lista_precio (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    clave VARCHAR(30) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (empresa_id, clave)
);

CREATE TABLE cliente (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    clave VARCHAR(30) NOT NULL,
    es_generico BOOLEAN NOT NULL DEFAULT FALSE,
    razon_social VARCHAR(180) NOT NULL,
    nombre_comercial VARCHAR(180),
    rfc VARCHAR(13) NOT NULL,
    codigo_postal VARCHAR(10),
    regimen_fiscal VARCHAR(10),
    email VARCHAR(150),
    telefono VARCHAR(40),
    direccion VARCHAR(250),
    condicion_pago VARCHAR(15) NOT NULL DEFAULT 'CONTADO'
        CHECK (condicion_pago IN ('CONTADO', 'CREDITO')),
    dias_credito INTEGER NOT NULL DEFAULT 0 CHECK (dias_credito >= 0),
    limite_credito NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (limite_credito >= 0),
    lista_precio_id BIGINT REFERENCES lista_precio(id),
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (empresa_id, clave)
);

CREATE TABLE producto_servicio (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    clave VARCHAR(40) NOT NULL,
    es_generico BOOLEAN NOT NULL DEFAULT FALSE,
    descripcion VARCHAR(250) NOT NULL,
    tipo VARCHAR(15) NOT NULL CHECK (tipo IN ('PRODUCTO', 'SERVICIO')),
    unidad_medida VARCHAR(20) NOT NULL DEFAULT 'PZA',
    precio_base NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (precio_base >= 0),
    impuesto_id BIGINT REFERENCES impuesto(id),
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (empresa_id, clave)
);

CREATE TABLE producto_precio (
    id BIGSERIAL PRIMARY KEY,
    lista_precio_id BIGINT NOT NULL REFERENCES lista_precio(id),
    producto_servicio_id BIGINT NOT NULL REFERENCES producto_servicio(id),
    precio NUMERIC(14, 2) NOT NULL CHECK (precio >= 0),
    UNIQUE (lista_precio_id, producto_servicio_id)
);

CREATE TABLE remision (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    sucursal_id BIGINT NOT NULL REFERENCES sucursal(id),
    folio VARCHAR(40) NOT NULL,
    fecha DATE NOT NULL,
    cliente_id BIGINT NOT NULL REFERENCES cliente(id),
    estado VARCHAR(25) NOT NULL DEFAULT 'PENDIENTE_FACTURAR'
        CHECK (estado IN ('PENDIENTE_FACTURAR', 'PARCIALMENTE_FACTURADA', 'FACTURADA', 'CANCELADA')),
    subtotal NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    descuento NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    impuestos_trasladados NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    impuestos_retenidos NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    total NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    observaciones TEXT,
    UNIQUE (empresa_id, sucursal_id, folio)
);

CREATE TABLE remision_detalle (
    id BIGSERIAL PRIMARY KEY,
    remision_id BIGINT NOT NULL REFERENCES remision(id),
    producto_servicio_id BIGINT NOT NULL REFERENCES producto_servicio(id),
    descripcion VARCHAR(250) NOT NULL,
    cantidad NUMERIC(14, 4) NOT NULL CHECK (cantidad > 0),
    cantidad_facturada NUMERIC(14, 4) NOT NULL DEFAULT 0.0000
        CHECK (cantidad_facturada >= 0 AND cantidad_facturada <= cantidad),
    precio_unitario NUMERIC(14, 2) NOT NULL CHECK (precio_unitario >= 0),
    descuento NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (descuento >= 0),
    impuestos_trasladados NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (impuestos_trasladados >= 0),
    impuestos_retenidos NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (impuestos_retenidos >= 0),
    importe_total NUMERIC(14, 2) NOT NULL DEFAULT 0.00
);

CREATE TABLE factura (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    sucursal_id BIGINT NOT NULL REFERENCES sucursal(id),
    folio VARCHAR(40) NOT NULL,
    fecha_emision DATE NOT NULL,
    fecha_vencimiento DATE,
    cliente_id BIGINT NOT NULL REFERENCES cliente(id),
    receptor_rfc VARCHAR(13),
    receptor_razon_social VARCHAR(180),
    receptor_codigo_postal VARCHAR(10),
    receptor_regimen_fiscal VARCHAR(10),
    receptor_email VARCHAR(150),
    condicion_pago VARCHAR(15) NOT NULL DEFAULT 'CONTADO'
        CHECK (condicion_pago IN ('CONTADO', 'CREDITO')),
    estado VARCHAR(15) NOT NULL DEFAULT 'BORRADOR'
        CHECK (estado IN ('BORRADOR', 'EMITIDA', 'CANCELADA')),
    subtotal NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    descuento NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    impuestos_trasladados NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    impuestos_retenidos NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    total NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    saldo_pendiente NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    observaciones TEXT,
    UNIQUE (empresa_id, sucursal_id, folio)
);

CREATE TABLE factura_detalle (
    id BIGSERIAL PRIMARY KEY,
    factura_id BIGINT NOT NULL REFERENCES factura(id),
    remision_detalle_id BIGINT REFERENCES remision_detalle(id),
    producto_servicio_id BIGINT NOT NULL REFERENCES producto_servicio(id),
    descripcion VARCHAR(250) NOT NULL,
    cantidad NUMERIC(14, 4) NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(14, 2) NOT NULL CHECK (precio_unitario >= 0),
    descuento NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (descuento >= 0),
    impuestos_trasladados NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (impuestos_trasladados >= 0),
    impuestos_retenidos NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (impuestos_retenidos >= 0),
    importe_total NUMERIC(14, 2) NOT NULL DEFAULT 0.00
);

CREATE TABLE ajuste_cxc (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    sucursal_id BIGINT NOT NULL REFERENCES sucursal(id),
    tipo VARCHAR(15) NOT NULL CHECK (tipo IN ('NOTA_CREDITO', 'NOTA_CARGO')),
    folio VARCHAR(40) NOT NULL,
    fecha DATE NOT NULL,
    cliente_id BIGINT NOT NULL REFERENCES cliente(id),
    factura_id BIGINT REFERENCES factura(id),
    remision_id BIGINT REFERENCES remision(id),
    motivo VARCHAR(250) NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'BORRADOR'
        CHECK (estado IN ('BORRADOR', 'APLICADA', 'CANCELADA')),
    subtotal NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    impuestos_trasladados NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    impuestos_retenidos NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    total NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    UNIQUE (empresa_id, sucursal_id, folio)
);

CREATE TABLE ajuste_cxc_detalle (
    id BIGSERIAL PRIMARY KEY,
    ajuste_cxc_id BIGINT NOT NULL REFERENCES ajuste_cxc(id),
    producto_servicio_id BIGINT REFERENCES producto_servicio(id),
    descripcion VARCHAR(250) NOT NULL,
    cantidad NUMERIC(14, 4) NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(14, 2) NOT NULL CHECK (precio_unitario >= 0),
    impuestos_trasladados NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (impuestos_trasladados >= 0),
    impuestos_retenidos NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (impuestos_retenidos >= 0),
    importe_total NUMERIC(14, 2) NOT NULL DEFAULT 0.00
);

CREATE TABLE pago_cxc (
    id BIGSERIAL PRIMARY KEY,
    empresa_id BIGINT NOT NULL REFERENCES empresa(id),
    sucursal_id BIGINT NOT NULL REFERENCES sucursal(id),
    folio VARCHAR(40) NOT NULL,
    fecha_pago DATE NOT NULL,
    cliente_id BIGINT NOT NULL REFERENCES cliente(id),
    tipo_ingreso VARCHAR(25) NOT NULL DEFAULT 'COBRANZA_FACTURA'
        CHECK (tipo_ingreso IN ('COBRANZA_FACTURA', 'ANTICIPO_PEDIDO', 'SALDO_A_FAVOR')),
    forma_pago VARCHAR(20) NOT NULL
        CHECK (forma_pago IN ('EFECTIVO', 'TRANSFERENCIA', 'TARJETA', 'CHEQUE', 'OTRO')),
    referencia VARCHAR(100),
    monto_total NUMERIC(14, 2) NOT NULL CHECK (monto_total > 0),
    saldo_no_aplicado NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (saldo_no_aplicado >= 0),
    estado VARCHAR(25) NOT NULL DEFAULT 'SIN_APLICAR'
        CHECK (estado IN ('APLICADO', 'PARCIALMENTE_APLICADO', 'SIN_APLICAR', 'CANCELADO')),
    UNIQUE (empresa_id, sucursal_id, folio)
);

CREATE TABLE aplicacion_pago (
    id BIGSERIAL PRIMARY KEY,
    pago_cxc_id BIGINT NOT NULL REFERENCES pago_cxc(id),
    factura_id BIGINT NOT NULL REFERENCES factura(id),
    monto_aplicado NUMERIC(14, 2) NOT NULL CHECK (monto_aplicado > 0),
    UNIQUE (pago_cxc_id, factura_id)
);

COMMIT;