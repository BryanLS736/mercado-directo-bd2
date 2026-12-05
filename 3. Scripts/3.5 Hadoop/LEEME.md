# 3.5 Hadoop / Spark / Hive — Mercado Directo

Capa Big Data del proyecto (basada en la Guía de Laboratorio 16): HDFS + YARN (Hadoop 3.5),
Spark 3.5 en JupyterLab, Hive 4 opcional. Lee PostgreSQL y MongoDB en vivo; Oracle y Cassandra
entran como CSV a HDFS. Resultado: `pedido_360` (85 200 pedidos) y una auditoría de consistencia.

Requisitos: Docker + compose, ~4.5 GB de RAM libres, carpetas hermanas 3.1, 3.3 y 3.4 presentes.
Detener antes cualquier stack de los laboratorios 15/16 (puertos 9870, 9000, 9864, 8088, 8042, 8888).

Orden (desde esta carpeta):

    ./00_preparar.sh          # revisa entorno y crea .env con claves aleatorias
    ./01_levantar.sh          # [--completo] [--hive]
    ./02_cargar_datos.sh      # Mongo + CSV a HDFS
    ./03_ejecutar_analisis.sh # ejecuta el notebook -> ./resultados
    ./04_verificar_hadoop.sh  # evidencia HDFS/YARN
    ./05_hive.sh              # opcional (requiere --hive)
    ./10_apagar.sh            # apaga conservando datos
    ./11_destruir.sh          # borra contenedores, volúmenes y red

Guía paso a paso: GUIA_HADOOP_MERCADO_DIRECTO.pdf (en la raíz del zip).
