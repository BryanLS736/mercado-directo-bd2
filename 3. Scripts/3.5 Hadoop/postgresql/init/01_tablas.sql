-- 01_tablas.sql  (generado a partir de 3.1 Postgresql/3_CREACION_TABLAS_INDICES.sql)
-- Igual que el original pero SIN las clausulas TABLESPACE (en el contenedor no existen
-- las carpetas C:/PostgreSQL/Tablespaces) y creando antes el esquema "mercado".
CREATE SCHEMA IF NOT EXISTS mercado;
SET search_path TO mercado, public;

-- =========================================================
-- CREACIÓN DE LAS TABLAS EN
-- -> ESQUEMA: mercado
-- -> TABLESPACE: ts_md_datos
-- =========================================================


-- =========================================================
-- 1. DEPARTAMENTO
-- =========================================================

CREATE TABLE mercado.departamento (
    departamento_id SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,

    CONSTRAINT uq_departamento_nombre
        UNIQUE (nombre)
);


-- =========================================================
-- 2. PROVINCIA
-- =========================================================

CREATE TABLE mercado.provincia (
    provincia_id SERIAL PRIMARY KEY,
    departamento_id INT NOT NULL,
    nombre VARCHAR(80) NOT NULL,

    CONSTRAINT fk_provincia_departamento
        FOREIGN KEY (departamento_id)
        REFERENCES mercado.departamento (departamento_id),

    CONSTRAINT uq_provincia_nombre
        UNIQUE (departamento_id, nombre)
);


-- =========================================================
-- 3. DISTRITO
-- =========================================================

CREATE TABLE mercado.distrito (
    distrito_id SERIAL PRIMARY KEY,
    provincia_id INT NOT NULL,
    nombre VARCHAR(80) NOT NULL,

    CONSTRAINT fk_distrito_provincia
        FOREIGN KEY (provincia_id)
        REFERENCES mercado.provincia (provincia_id),

    CONSTRAINT uq_distrito_nombre
        UNIQUE (provincia_id, nombre)
);


-- =========================================================
-- 4. AGRICULTOR
-- =========================================================

CREATE TABLE mercado.agricultor (
    agricultor_id SERIAL PRIMARY KEY,
    tipo_documento VARCHAR(3) NOT NULL,
    numero_documento VARCHAR(20) NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo_contacto VARCHAR(150),
    fecha_registro TIMESTAMP NOT NULL,

    CONSTRAINT uq_agricultor_documento
        UNIQUE (tipo_documento, numero_documento),

    CONSTRAINT ck_agricultor_tipo_documento
        CHECK (tipo_documento IN ('DNI', 'CE'))
);


-- =========================================================
-- 5. UBICACION AGRICULTOR
-- =========================================================

CREATE TABLE mercado.ubicacion_agricultor (
    ubicacion_agricultor_id SERIAL PRIMARY KEY,
    agricultor_id INT NOT NULL,
    direccion VARCHAR(250) NOT NULL,
    distrito_id INT NOT NULL,
    referencia VARCHAR(250),
    es_principal BOOLEAN NOT NULL,

    CONSTRAINT fk_ubicacion_agricultor
        FOREIGN KEY (agricultor_id)
        REFERENCES mercado.agricultor (agricultor_id),

    CONSTRAINT fk_ubicacion_distrito
        FOREIGN KEY (distrito_id)
        REFERENCES mercado.distrito (distrito_id)
);


-- =========================================================
-- 6. CATEGORIA
-- =========================================================

CREATE TABLE mercado.categoria (
    categoria_id SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    descripcion VARCHAR(200),

    CONSTRAINT uq_categoria_nombre
        UNIQUE (nombre)
);


-- =========================================================
-- 7. PRODUCTO
-- =========================================================

CREATE TABLE mercado.producto (
    producto_id SERIAL PRIMARY KEY,
    categoria_id INT NOT NULL,
    unidad_medida VARCHAR(2) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(250),

    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (categoria_id)
        REFERENCES mercado.categoria (categoria_id),

    CONSTRAINT ck_producto_unidad_medida
        CHECK (unidad_medida = 'KG')
);


-- =========================================================
-- 8. OFERTA COSECHA
-- =========================================================

CREATE TABLE mercado.oferta_cosecha (
    oferta_id SERIAL PRIMARY KEY,
    ubicacion_agricultor_id INT NOT NULL,
    producto_id INT NOT NULL,
    fecha_publicacion TIMESTAMP NOT NULL,
    fecha_cosecha_estimada DATE NOT NULL,
    fecha_disponibilidad DATE NOT NULL,
    precio_kg NUMERIC(12,2) NOT NULL,
    observaciones VARCHAR(300),

    CONSTRAINT fk_oferta_ubicacion
        FOREIGN KEY (ubicacion_agricultor_id)
        REFERENCES mercado.ubicacion_agricultor (ubicacion_agricultor_id),

    CONSTRAINT fk_oferta_producto
        FOREIGN KEY (producto_id)
        REFERENCES mercado.producto (producto_id)
);


-- =========================================================
-- 9. CLIENTE CONSUMIDOR
-- =========================================================

CREATE TABLE mercado.cliente_consumidor (
    cliente_id SERIAL PRIMARY KEY,
    tipo_cliente VARCHAR(30) NOT NULL,
    tipo_documento VARCHAR(10) NOT NULL,
    numero_documento VARCHAR(20) NOT NULL,
    nombre_razon_social VARCHAR(150) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo_contacto VARCHAR(150),
    fecha_registro TIMESTAMP NOT NULL,

    CONSTRAINT uq_cliente_documento
        UNIQUE (tipo_documento, numero_documento),

    CONSTRAINT ck_cliente_tipo
        CHECK (tipo_cliente IN ('FAMILIA', 'RESTAURANTE', 'MAYORISTA')),

    CONSTRAINT ck_cliente_tipo_documento
        CHECK (tipo_documento IN ('DNI', 'RUC'))
);


-- =========================================================
-- 10. DIRECCION CLIENTE
-- =========================================================

CREATE TABLE mercado.direccion_cliente (
    direccion_id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL,
    direccion VARCHAR(250) NOT NULL,
    distrito_id INT NOT NULL,
    referencia VARCHAR(250),
    es_principal BOOLEAN NOT NULL,

    CONSTRAINT fk_direccion_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES mercado.cliente_consumidor (cliente_id),

    CONSTRAINT fk_direccion_distrito
        FOREIGN KEY (distrito_id)
        REFERENCES mercado.distrito (distrito_id)
);


-- =========================================================
-- 11. PEDIDO
-- =========================================================

CREATE TABLE mercado.pedido (
    pedido_id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL,
    direccion_id INT NOT NULL,
    fecha_pedido TIMESTAMP NOT NULL,
    fecha_entrega_solicitada DATE NOT NULL,
    costo_envio NUMERIC(12,2) NOT NULL,
    observaciones VARCHAR(300),

    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES mercado.cliente_consumidor (cliente_id),

    CONSTRAINT fk_pedido_direccion
        FOREIGN KEY (direccion_id)
        REFERENCES mercado.direccion_cliente (direccion_id)
);


-- =========================================================
-- 12. DETALLE PEDIDO
-- =========================================================

CREATE TABLE mercado.detalle_pedido (
    detalle_pedido_id SERIAL PRIMARY KEY,
    pedido_id INT NOT NULL,
    oferta_id INT NOT NULL,
    cantidad_kg NUMERIC(12,3) NOT NULL,
    precio_acordado NUMERIC(12,2) NOT NULL,

    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES mercado.pedido (pedido_id),

    CONSTRAINT fk_detalle_oferta
        FOREIGN KEY (oferta_id)
        REFERENCES mercado.oferta_cosecha (oferta_id)
);


-- =========================================================
-- 13. PEDIDO AGRUPADO
-- =========================================================

CREATE TABLE mercado.pedido_agrupado (
    pedido_agrupado_id SERIAL PRIMARY KEY,
    fecha_agrupacion TIMESTAMP NOT NULL,
    fecha_entrega_programada DATE NOT NULL,
    observaciones VARCHAR(300)
);


-- =========================================================
-- 14. DETALLE PEDIDO AGRUPADO
-- =========================================================

CREATE TABLE mercado.detalle_pedido_agrupado (
    detalle_pedido_agrupado_id SERIAL PRIMARY KEY,
    pedido_agrupado_id INT NOT NULL,
    detalle_pedido_id INT NOT NULL,
    cantidad_agrupada NUMERIC(12,3) NOT NULL,

    CONSTRAINT fk_detalle_agrupado_pedido
        FOREIGN KEY (pedido_agrupado_id)
        REFERENCES mercado.pedido_agrupado (pedido_agrupado_id),

    CONSTRAINT fk_detalle_agrupado_detalle
        FOREIGN KEY (detalle_pedido_id)
        REFERENCES mercado.detalle_pedido (detalle_pedido_id),

    CONSTRAINT uq_pedido_agrupado_detalle
        UNIQUE (pedido_agrupado_id, detalle_pedido_id)
);

