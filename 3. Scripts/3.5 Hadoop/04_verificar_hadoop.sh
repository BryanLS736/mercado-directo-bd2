#!/usr/bin/env bash
# Paso 4: verificacion con las herramientas nativas de Hadoop (HDFS y YARN). Evidencia E7.
# Guarda todo lo que imprime en resultados/evidencia_hadoop.txt
source "$(dirname "$0")/lib.sh"
mkdir -p resultados
exec > >(tee resultados/evidencia_hadoop.txt) 2>&1
R=/mercado/resultados/pedido_360
t() { echo; echo "\$ $*"; "$@"; }

echo "################ HDFS ################"
t docker exec md_namenode hdfs dfs -ls /mercado/resultados
t docker exec md_namenode hdfs dfs -ls $R
t docker exec md_namenode hdfs dfs -du -h /mercado/resultados
t docker exec md_namenode hdfs dfs -count /mercado/resultados
t docker exec md_namenode sh -c "hdfs dfs -stat '%n %o %r %Y' $R/part-*.parquet | head -3"
t docker exec md_namenode hdfs dfsadmin -report
t docker exec md_namenode hdfs fsck $R -files -blocks
echo; echo "\$ hdfs dfs -cat /mercado/resultados_csv/top_agricultores/part-*.csv"
docker exec md_namenode sh -c "hdfs dfs -cat /mercado/resultados_csv/top_agricultores/part-*.csv"
echo; echo "\$ hdfs dfs -cat /mercado/resultados_csv/auditoria_consistencia/part-*.csv"
docker exec md_namenode sh -c "hdfs dfs -cat /mercado/resultados_csv/auditoria_consistencia/part-*.csv"

echo; echo "################ YARN ################"
# Spark corre en modo local, asi que YARN no tendria aplicaciones. Se lanza un trabajo MapReduce
# de ejemplo (calculo de Pi) para que el ResourceManager registre una.
echo "\$ yarn jar hadoop-mapreduce-examples pi 2 10"
docker exec md_resourcemanager sh -c 'yarn jar /opt/hadoop/share/hadoop/mapreduce/hadoop-mapreduce-examples-*.jar pi 2 10' 2>&1 | tail -8
t docker exec md_resourcemanager yarn node -list -all
t docker exec md_resourcemanager yarn application -list -appStates ALL
APP=$(docker exec md_resourcemanager yarn application -list -appStates ALL 2>/dev/null | awk '/^application_/{print $1}' | tail -1)
if [ -n "$APP" ]; then
  t docker exec md_resourcemanager yarn application -status "$APP"
  echo; echo "\$ yarn logs -applicationId $APP   (primeras 25 lineas)"
  docker exec md_resourcemanager yarn logs -applicationId "$APP" 2>&1 | head -25
fi
echo; echo "Evidencia guardada en resultados/evidencia_hadoop.txt"
