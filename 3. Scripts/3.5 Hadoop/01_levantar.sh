#!/usr/bin/env bash
# Paso 1: levanta Hadoop, PostgreSQL, MongoDB y Jupyter (en ese orden, esperando a cada uno).
#   ./01_levantar.sh              4 contenedores de Hadoop (ligero)
#   ./01_levantar.sh --completo   agrega historyserver y Portainer
#   ./01_levantar.sh --hive       agrega Hive (opcional)
set -e
source "$(dirname "$0")/lib.sh"
COMPLETO=""; HIVE=""
for a in "$@"; do case "$a" in --completo) COMPLETO="--profile completo";; --hive) HIVE=1;; esac; done

docker network create "$NET" >/dev/null 2>&1 || true

echo "== 1/5 Preparando HDFS (permisos y formato, solo la primera vez) =="
docker pull -q "$IMG_HADOOP" >/dev/null
UIDGID=$(docker run --rm --entrypoint sh "$IMG_HADOOP" -c 'echo "$(id -u):$(id -g)"')
echo "   El usuario de Hadoop dentro de la imagen es $UIDGID"
dc hadoop run --rm -T --no-deps --user root --entrypoint sh namenode -c "mkdir -p /tmp/hadoop-root/dfs/name && chown -R $UIDGID /tmp/hadoop-root/dfs/name" >/dev/null
dc hadoop run --rm -T --no-deps --user root --entrypoint sh datanode -c "mkdir -p /tmp/hadoop-root/dfs/data && chown -R $UIDGID /tmp/hadoop-root/dfs/data" >/dev/null
# Formatear SOLO si el NameNode no tiene metadatos: volver a formatear borraria todo HDFS
if dc hadoop run --rm -T --no-deps --entrypoint sh namenode -c "test -f /tmp/hadoop-root/dfs/name/current/VERSION" >/dev/null 2>&1; then
  echo "   NameNode ya formateado: no se vuelve a formatear."
else
  dc hadoop run --rm -T --no-deps namenode hdfs namenode -format -nonInteractive >/dev/null 2>&1 \
    && echo "   NameNode formateado." || { echo "ERROR al formatear el NameNode"; exit 1; }
fi

echo "== 2/5 Levantando Hadoop (HDFS + YARN) =="
dc hadoop $COMPLETO up -d
printf "   Esperando a HDFS (NameNode y DataNode) "
esperar 240 hdfs_listo || { echo; echo "ERROR: HDFS no quedo listo. Revisa: docker logs md_namenode / md_datanode"; exit 1; }
echo " listo"
printf "   Esperando a YARN (NodeManager) "
esperar 240 yarn_listo || { echo; echo "ERROR: YARN no quedo listo. Revisa: docker logs md_resourcemanager / md_nodemanager"; exit 1; }
echo " listo"
docker exec md_namenode hdfs dfs -mkdir -p /mercado/oracle /mercado/cassandra /mercado/resultados
docker exec md_namenode hdfs dfs -chmod -R 777 /mercado

echo "== 3/5 Levantando PostgreSQL (la primera vez carga 368 000 lineas de datos: 1-3 minutos) =="
dc postgresql up -d
printf "   Esperando a que termine la carga "
esperar 600 saludable md_postgres || { echo; echo "ERROR: PostgreSQL no quedo listo. Revisa: docker logs md_postgres"; exit 1; }
echo " listo"

echo "== 4/5 Levantando MongoDB =="
dc mongo up -d
printf "   Esperando a MongoDB "
esperar 180 saludable md_mongo || { echo; echo "ERROR: MongoDB no quedo listo. Revisa: docker logs md_mongo"; exit 1; }
echo " listo"

echo "== 5/5 Levantando JupyterLab =="
dc jupyter up -d
printf "   Esperando a JupyterLab "
esperar 180 docker exec md_jupyter python -c "import socket; socket.create_connection(('localhost', 8888), 2)" || { echo; echo "ERROR: Jupyter no respondio. Revisa: docker logs md_jupyter"; exit 1; }
echo " listo"

if [ -n "$HIVE" ]; then
  echo "== Hive (opcional) =="
  dc hive up -d
  echo "   Hive tarda ~1 minuto en estar listo (HiveServer2 en el puerto 10000)."
fi

echo
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep -E "NAMES|md_"
echo
echo "Accesos:"
echo "  HDFS NameNode : http://localhost:9870"
echo "  YARN          : http://localhost:8088"
echo "  JupyterLab    : http://localhost:8888/?token=$JUPYTER_TOKEN"
[ -n "$COMPLETO" ] && echo "  Portainer     : https://localhost:9443   |   HistoryServer: http://localhost:19888"
echo
echo "Siguiente paso: ./02_cargar_datos.sh"
