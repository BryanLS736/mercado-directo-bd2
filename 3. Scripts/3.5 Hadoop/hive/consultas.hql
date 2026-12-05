-- hive/consultas.hql  (Paso 5, opcional)  -  se ejecuta con ./05_hive.sh
-- Tablas EXTERNAS sobre los Parquet que Spark dejo en HDFS (borrar la tabla no borra los datos).
-- Los tipos son los que escribe Spark: conteos = BIGINT, importes = DOUBLE.
-- La ruta es completa (hdfs://namenode:9000/...) para no depender del fs.defaultFS de Hive.

DROP TABLE IF EXISTS ventas_categoria_depto;
CREATE EXTERNAL TABLE ventas_categoria_depto (
    departamento STRING, categoria STRING, pedidos BIGINT, kg DOUBLE, venta DOUBLE)
STORED AS PARQUET
LOCATION 'hdfs://namenode:9000/mercado/resultados/ventas_categoria_depto';

DROP TABLE IF EXISTS conciliacion_resumen;
CREATE EXTERNAL TABLE conciliacion_resumen (
    conciliacion STRING, estado_pago STRING, pedidos BIGINT, total_pedidos DOUBLE)
STORED AS PARQUET
LOCATION 'hdfs://namenode:9000/mercado/resultados/conciliacion_resumen';

DROP TABLE IF EXISTS top_agricultores;
CREATE EXTERNAL TABLE top_agricultores (
    agricultor_id INT, agricultor STRING, venta DOUBLE, pedidos BIGINT,
    puntuacion_promedio DOUBLE, calificaciones INT)
STORED AS PARQUET
LOCATION 'hdfs://namenode:9000/mercado/resultados/top_agricultores';

DROP TABLE IF EXISTS auditoria_consistencia;
CREATE EXTERNAL TABLE auditoria_consistencia (
    prueba STRING, valor_a DOUBLE, valor_b DOUBLE, resultado STRING)
STORED AS PARQUET
LOCATION 'hdfs://namenode:9000/mercado/resultados/auditoria_consistencia';

-- Consulta 1: ventas totales por departamento de origen (esperado: Lima primero)
SELECT departamento, ROUND(SUM(venta), 2) AS venta_total
FROM ventas_categoria_depto
GROUP BY departamento
ORDER BY venta_total DESC
LIMIT 5;

-- Consulta 2: resumen de conciliacion de pagos (esperado: CONCILIADO = 83227 pedidos)
SELECT conciliacion, estado_pago, pedidos
FROM conciliacion_resumen
ORDER BY pedidos DESC;

-- Consulta 3: los 5 agricultores que mas venden y su calificacion
SELECT agricultor, venta, puntuacion_promedio
FROM top_agricultores
ORDER BY venta DESC
LIMIT 5;

-- Consulta 4: auditoria de consistencia entre gestores (todas deben decir OK)
SELECT prueba, resultado FROM auditoria_consistencia;
