#!/usr/bin/env bash
# Funciones comunes (las usan los demas scripts con: source ./lib.sh)
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
NET=mercado_bigdata_net
IMG_HADOOP=apache/hadoop:3.5.0

[ -f .env ] || { echo "Falta .env: ejecuta primero ./00_preparar.sh"; exit 1; }
set -a; source .env; set +a

# dc <modulo> <args de docker compose>   ej.: dc hadoop up -d
dc() { local m="$1"; shift; ( cd "$ROOT/$m" && docker compose --env-file "$ROOT/.env" "$@" ); }

# Espera hasta que el comando $2... sea verdadero (maximo $1 segundos)
esperar() {
  local limite="$1"; shift; local t=0
  until "$@" >/dev/null 2>&1; do
    sleep 5; t=$((t+5))
    [ "$t" -ge "$limite" ] && return 1
    printf '.'
  done
  return 0
}
hdfs_listo()  { docker exec md_namenode hdfs dfsadmin -safemode get 2>/dev/null | grep -q "OFF" \
                && docker exec md_namenode hdfs dfsadmin -report 2>/dev/null | grep -q "Live datanodes (1)"; }
yarn_listo()  { docker exec md_resourcemanager yarn node -list 2>/dev/null | grep -q "RUNNING"; }
saludable()   { [ "$(docker inspect -f '{{.State.Health.Status}}' "$1" 2>/dev/null)" = "healthy" ]; }
