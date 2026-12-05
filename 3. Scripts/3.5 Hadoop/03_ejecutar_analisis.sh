#!/usr/bin/env bash
# Paso 3: ejecuta el cuaderno completo (mercado_trazabilidad.ipynb) sin abrir el navegador y guarda
# la copia ejecutada (.ipynb y .html con todas las salidas) en ./resultados  -> evidencias E2 a E6.
# La primera vez Spark descarga los conectores de Maven (necesita Internet, ~1 minuto).
set -e
source "$(dirname "$0")/lib.sh"
docker ps --format '{{.Names}}' | grep -qx md_jupyter || { echo "Primero ejecuta ./01_levantar.sh"; exit 1; }
mkdir -p resultados
NB=mercado_trazabilidad
echo "Ejecutando el cuaderno (puede tardar 3-6 minutos)..."
docker exec md_jupyter sh -c "rm -rf /tmp/out && mkdir -p /tmp/out && cd /home/jovyan/work &&
  jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=1800 \
     --output-dir /tmp/out --output ${NB}_ejecutado $NB.ipynb &&
  jupyter nbconvert --to html --output-dir /tmp/out /tmp/out/${NB}_ejecutado.ipynb" 2>&1 | grep -v -E "^\[NbConvertApp\] (Converting|Writing)" || true
docker cp md_jupyter:/tmp/out/${NB}_ejecutado.ipynb resultados/ 2>/dev/null || { echo "ERROR: el cuaderno no termino. Ejecuta de nuevo y mira el mensaje de error de arriba."; exit 1; }
docker cp md_jupyter:/tmp/out/${NB}_ejecutado.html  resultados/
echo
echo "Cuaderno ejecutado: resultados/${NB}_ejecutado.html  (abrelo en el navegador)"
echo "Parquet en HDFS:"
docker exec md_namenode hdfs dfs -ls /mercado/resultados
echo "Siguiente paso: ./04_verificar_hadoop.sh"
