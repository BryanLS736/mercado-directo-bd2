#!/usr/bin/env bash
# Paso 5 (OPCIONAL): consulta con HiveQL los Parquet que Spark dejo en HDFS.
# Requiere:  ./01_levantar.sh --hive   y haber ejecutado ./03_ejecutar_analisis.sh
set -e
source "$(dirname "$0")/lib.sh"
docker ps --format '{{.Names}}' | grep -qx md_hive || { echo "Hive no esta levantado. Ejecuta: ./01_levantar.sh --hive  (y espera ~1 minuto)"; exit 1; }
printf "Esperando a HiveServer2 "
esperar 240 docker exec md_hive beeline -u jdbc:hive2://localhost:10000/ -e "SHOW DATABASES;" || { echo; echo "HiveServer2 aun no responde. Mira: docker logs md_hive"; exit 1; }
echo " listo"
docker exec md_hive mkdir -p /tmp/hql
docker cp "$ROOT/hive/consultas.hql" md_hive:/tmp/hql/consultas.hql
docker exec md_hive beeline -u jdbc:hive2://localhost:10000/ -f /tmp/hql/consultas.hql
