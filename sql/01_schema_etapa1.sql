CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(120) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    limite_credito NUMERIC(12, 2) NOT NULL CHECK (limite_credito >= 0),
    saldo_actual NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (saldo_actual >= 0)
);

CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    sku VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(160) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    precio_unitario NUMERIC(12, 2) NOT NULL CHECK (precio_unitario >= 0),
    stock_fisico INTEGER NOT NULL DEFAULT 0 CHECK (stock_fisico >= 0),
    stock_reservado INTEGER NOT NULL DEFAULT 0 CHECK (stock_reservado >= 0),
    CHECK (stock_reservado <= stock_fisico)
);

CREATE TABLE facturas (
    id SERIAL PRIMARY KEY,
    folio VARCHAR(30) NOT NULL UNIQUE,
    cliente_id INTEGER NOT NULL REFERENCES clientes(id),
    subtotal NUMERIC(12, 2) NOT NULL CHECK (subtotal >= 0),
    iva NUMERIC(12, 2) NOT NULL CHECK (iva >= 0),
    total NUMERIC(12, 2) NOT NULL CHECK (total >= 0),
    estado VARCHAR(20) NOT NULL DEFAULT 'EMITIDA'
);

CREATE TABLE detalle_factura (
    id SERIAL PRIMARY KEY,
    factura_id INTEGER NOT NULL REFERENCES facturas(id) ON DELETE CASCADE,
    producto_id INTEGER NOT NULL REFERENCES productos(id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(12, 2) NOT NULL CHECK (precio_unitario >= 0)
);

CREATE TABLE movimientos_inventario (
    id SERIAL PRIMARY KEY,
    producto_id INTEGER NOT NULL REFERENCES productos(id),
    tipo VARCHAR(20) NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    referencia VARCHAR(60) NOT NULL,
    creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pagos (
    id SERIAL PRIMARY KEY,
    factura_id INTEGER NOT NULL REFERENCES facturas(id),
    monto NUMERIC(12, 2) NOT NULL CHECK (monto > 0),
    referencia_idempotencia VARCHAR(80) NOT NULL UNIQUE,
    pagado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);