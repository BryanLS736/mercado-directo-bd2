-- 03_indices.sql  (generado a partir de 3.1 Postgresql/3_CREACION_TABLAS_INDICES.sql)
-- Indices adicionales, creados DESPUES de la carga para que sea mas rapida. Sin TABLESPACE.
-- ============================================================
-- MERCADO DIRECTO
-- CREACIÓN DE ÍNDICES
-- ============================================================
-- Los índices se almacenan en el tablespace:
--     ts_md_indices
--
-- PostgreSQL ya crea automáticamente índices para:
--     PRIMARY KEY
--     UNIQUE
--
-- Por ello, aquí solo se crean índices adicionales
-- para las claves foráneas y columnas de consulta frecuente.
-- ============================================================


-- ============================================================
-- 1. ÍNDICES DE AGRICULTORES
-- ============================================================
 
-- Permite consultar rápidamente las ubicaciones
-- registradas para cada agricultor.
CREATE INDEX idx_ubicacion_agricultor_agricultor
ON mercado.ubicacion_agricultor (agricultor_id);
 
 
-- Permite consultar las ubicaciones según distrito.
CREATE INDEX idx_ubicacion_agricultor_distrito
ON mercado.ubicacion_agricultor (distrito_id);
 
 
-- ============================================================
-- 2. ÍNDICES DE PRODUCTOS
-- ============================================================
 
-- Permite consultar rápidamente los productos
-- pertenecientes a una categoría.
CREATE INDEX idx_producto_categoria
ON mercado.producto (categoria_id);
 
 
-- ============================================================
-- 3. ÍNDICES DE OFERTAS DE COSECHA
-- ============================================================
 
-- Permite consultar las ofertas asociadas
-- a una ubicación de agricultor.
CREATE INDEX idx_oferta_ubicacion
ON mercado.oferta_cosecha (ubicacion_agricultor_id);
 
 
-- Permite consultar las ofertas según producto.
CREATE INDEX idx_oferta_producto
ON mercado.oferta_cosecha (producto_id);
 
 
-- Permite buscar ofertas según fecha de disponibilidad.
CREATE INDEX idx_oferta_fecha_disponibilidad
ON mercado.oferta_cosecha (fecha_disponibilidad);
 
 
-- ============================================================
-- 4. ÍNDICES DE CLIENTES
-- ============================================================
 
-- Permite consultar rápidamente las direcciones
-- pertenecientes a un cliente.
CREATE INDEX idx_direccion_cliente_cliente
ON mercado.direccion_cliente (cliente_id);
 
 
-- Permite consultar las direcciones según distrito.
CREATE INDEX idx_direccion_cliente_distrito
ON mercado.direccion_cliente (distrito_id);
 
 
-- ============================================================
-- 5. ÍNDICES DE PEDIDOS
-- ============================================================
 
-- Permite consultar rápidamente los pedidos
-- realizados por un cliente.
CREATE INDEX idx_pedido_cliente
ON mercado.pedido (cliente_id);
 
 
-- Permite consultar los pedidos asociados
-- a una dirección.
CREATE INDEX idx_pedido_direccion
ON mercado.pedido (direccion_id);
 
 
-- Permite consultar pedidos según la fecha solicitada
-- de entrega.
CREATE INDEX idx_pedido_fecha_entrega
ON mercado.pedido (fecha_entrega_solicitada);
 
 
-- ============================================================
-- 6. ÍNDICES DE DETALLE DE PEDIDO
-- ============================================================
 
-- Permite consultar rápidamente los detalles
-- pertenecientes a un pedido.
CREATE INDEX idx_detalle_pedido_pedido
ON mercado.detalle_pedido (pedido_id);
 
 
-- Permite consultar los pedidos que utilizan
-- una determinada oferta de cosecha.
CREATE INDEX idx_detalle_pedido_oferta
ON mercado.detalle_pedido (oferta_id);
 
 
-- ============================================================
-- 7. ÍNDICES DE PEDIDOS AGRUPADOS
-- ============================================================
 
-- Permite consultar los pedidos agrupados
-- a partir de un detalle de pedido.
-- (Es la segunda columna de la UNIQUE compuesta
--  uq_pedido_agrupado_detalle, por lo que SÍ necesita
--  su propio índice: el índice compuesto no sirve
--  para buscar solo por esta columna).

CREATE INDEX idx_detalle_agrupado_detalle_pedido
ON mercado.detalle_pedido_agrupado (detalle_pedido_id);
 
 
-- Permite consultar pedidos agrupados
-- según su fecha de entrega programada.

CREATE INDEX idx_pedido_agrupado_fecha_entrega
ON mercado.pedido_agrupado (fecha_entrega_programada);
 
 
-- ============================================================
-- FIN DE LA CREACIÓN DE ÍNDICES
-- ============================================================

