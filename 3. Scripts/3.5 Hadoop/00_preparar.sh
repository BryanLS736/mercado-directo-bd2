#!/usr/bin/env bash
# Paso 0: comprueba Docker, memoria y puertos; crea el archivo .env (contraseñas aleatorias) y la red.
set -e
cd "$(dirname "$0")"
command -v docker >/dev/null || { echo "Docker no esta instalado. Ver la guia, seccion 3."; exit 1; }
docker compose version >/dev/null 2>&1 || { echo "Falta el plugin 'docker compose'. Ver la guia, seccion 3."; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker no esta en ejecucion (o tu usuario no tiene permiso). Ver la guia, seccion 3."; exit 1; }
command -v openssl >/dev/null || { echo "Falta openssl: sudo apt install -y openssl"; exit 1; }

# --- carpetas del proyecto que este laboratorio reutiliza (no se copian) ---
for f in "../3.1 Postgresql/4_INSERCIONES_TOTALES.sql" "../3.3 MongoDB/1_CREAR_COLECCIONES.js" \
         "../3.3 MongoDB/datos/calificaciones.jsonl" "../3.4 Cassandra/datos/pedidos_por_cliente.csv" \
         "datos_oracle/pago.csv"; do
  [ -f "$f" ] || { echo "No encuentro: $f"; echo "Esta carpeta ('3.5 Hadoop') debe estar junto a 3.1 Postgresql, 3.3 MongoDB y 3.4 Cassandra."; exit 1; }
done

# --- memoria ---
disp_mb=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)
if [ "$disp_mb" -gt 0 ] && [ "$disp_mb" -lt 4500 ]; then
  echo "AVISO: solo hay ${disp_mb} MB de memoria libre. El laboratorio necesita ~4,5 GB."
  echo "       Detén otros laboratorios (docker ps) o cierra programas antes de continuar."
fi

# --- contenedores o puertos de otros laboratorios (Lab 15/16) ---
ocupados=""
for p in 9870 9000 9864 8088 8042 8888; do
  if (ss -ltn 2>/dev/null || netstat -ltn 2>/dev/null) | grep -qE "[:.]${p}[[:space:]]"; then ocupados="$ocupados $p"; fi
done
if [ -n "$ocupados" ]; then
  echo "AVISO: estos puertos ya estan en uso:$ocupados"
  echo "       Si son de otro laboratorio de Hadoop/Jupyter, detenlo primero (./stop-all.sh en su carpeta)."
  echo "       Si no, este laboratorio no podra publicar esos puertos."
fi

# --- .env con contraseñas aleatorias (no se sube a GitHub) ---
if [ ! -f .env ]; then
  {
    echo "PG_USER=mercado"
    echo "PG_PASSWORD=$(openssl rand -hex 16)"
    echo "JUPYTER_TOKEN=$(openssl rand -hex 12)"
  } > .env
  chmod 600 .env
  echo "Creado .env (contiene la contraseña de PostgreSQL y el token de Jupyter; no lo compartas)"
fi
mkdir -p resultados
docker network create mercado_bigdata_net >/dev/null 2>&1 && echo "Red mercado_bigdata_net creada" || echo "Red mercado_bigdata_net ya existe"
echo "Listo. Siguiente paso: ./01_levantar.sh"
