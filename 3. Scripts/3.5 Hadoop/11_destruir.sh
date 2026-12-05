#!/usr/bin/env bash
# Elimina contenedores Y VOLUMENES de este laboratorio (se pierden los datos de HDFS, PostgreSQL y MongoDB).
source "$(dirname "$0")/lib.sh"
read -p "Esto borra TODOS los datos del laboratorio Big Data. ¿Seguro? (s/N): " c
[[ "$c" =~ ^[sS]$ ]] || { echo "Cancelado."; exit 0; }
for m in hive jupyter mongo postgresql; do dc $m down -v 2>/dev/null; done
dc hadoop --profile completo down -v
docker network rm "$NET" 2>/dev/null || true
echo "Laboratorio destruido. Para empezar de nuevo: ./00_preparar.sh y ./01_levantar.sh"
