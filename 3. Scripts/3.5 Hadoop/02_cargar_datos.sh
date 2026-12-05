#!/usr/bin/env bash
# Paso 2: carga MongoDB (4 colecciones) y deja en HDFS los CSV de Oracle y Cassandra.
# (PostgreSQL ya se cargo solo al levantarlo.) Se puede repetir sin problema.
set -e
source "$(dirname "$0")/lib.sh"
docker ps --format '{{.Names}}' | grep -qx md_namenode || { echo "Primero ejecuta ./01_levantar.sh"; exit 1; }

echo "== PostgreSQL: comprobando la carga automatica =="
docker exec md_postgres psql -U "$PG_USER" -d mercado_directo -tA -c \
  "SELECT 'pedido='||count(*) FROM mercado.pedido UNION ALL SELECT 'detalle_pedido='||count(*) FROM mercado.detalle_pedido UNION ALL SELECT 'oferta_cosecha='||count(*) FROM mercado.oferta_cosecha"

echo; echo "== MongoDB: colecciones, validadores e indices =="
docker exec md_mongo mongosh --quiet --file /proyecto/1_CREAR_COLECCIONES.js >/dev/null
for c in seguimiento_ruta calificaciones incidencias perfil_agricultor; do
  printf "   Cargando %s ... " "$c"
  docker exec md_mongo mongoimport --quiet --db mercado_nosql --collection "$c" \
     --file "/proyecto/datos/$c.jsonl" --numInsertionWorkers 2
  echo ok
done
echo "   Conteos (deben ser 6446, 33077, 6625 y 2331):"
docker exec md_mongo mongosh --quiet --eval '
  const b = db.getSiblingDB("mercado_nosql");
  b.getCollectionNames().sort().forEach(c => print("     " + c + ": " + b[c].countDocuments()))'

echo; echo "== HDFS: CSV de Oracle y Cassandra (zona de aterrizaje) =="
docker exec -u 0 md_namenode sh -c 'rm -rf /tmp/landing && mkdir -p /tmp/landing && chmod 777 /tmp/landing'
docker cp "$ROOT/datos_oracle/." md_namenode:/tmp/landing/oracle
docker cp "$ROOT/../3.4 Cassandra/datos/." md_namenode:/tmp/landing/cassandra
docker exec -u 0 md_namenode chmod -R a+rX /tmp/landing
docker exec md_namenode sh -c '
  set -e
  for origen in oracle cassandra; do
    for f in /tmp/landing/$origen/*.csv; do
      t=$(basename "$f" .csv)
      hdfs dfs -mkdir -p /mercado/$origen/$t
      hdfs dfs -put -f "$f" /mercado/$origen/$t/
    done
  done'
docker exec -u 0 md_namenode rm -rf /tmp/landing
docker exec md_namenode hdfs dfs -chmod -R 777 /mercado
echo "   Archivos en HDFS:"
docker exec md_namenode hdfs dfs -count -h /mercado/oracle /mercado/cassandra
echo
echo "   Control de filas (CSV con encabezado = filas + 1):"
for par in "oracle pago 85723" "oracle ruta_pedido 85201" "oracle entrega 85201" "cassandra pedidos_por_cliente 85201"; do
  set -- $par
  n=$(docker exec md_namenode sh -c "hdfs dfs -cat /mercado/$1/$2/$2.csv | wc -l")
  [ "$n" = "$3" ] && echo "     $1/$2: $n  OK" || { echo "     $1/$2: $n  (esperado $3)  FALLA"; exit 1; }
done
echo; echo "Listo. Siguiente paso: ./03_ejecutar_analisis.sh  (o abrir el cuaderno en Jupyter)"
