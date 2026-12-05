#!/usr/bin/env bash
# Detiene todo SIN borrar datos (HDFS, PostgreSQL y MongoDB se conservan). Para volver: ./01_levantar.sh
source "$(dirname "$0")/lib.sh"
for m in hive jupyter mongo postgresql; do dc $m stop 2>/dev/null; done
dc hadoop --profile completo stop
echo "Detenido. Los datos se conservan."
