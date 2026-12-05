#!/bin/bash
# descargar_jars.sh - Para trabajar SIN Internet dentro de Jupyter (spark.jars con rutas locales).
# Ejecutelo una vez con Internet. Con spark.jars no hay resolucion de dependencias, por eso
# hace falta tambien mongodb-driver-core (el zip original no lo traia).
set -e
cd "$(dirname "$0")"
M=https://repo1.maven.org/maven2
get() { [ -f "$(basename $1)" ] || curl -fLO "$M/$1"; }
get org/postgresql/postgresql/42.7.4/postgresql-42.7.4.jar
get org/mongodb/spark/mongo-spark-connector_2.12/10.7.0/mongo-spark-connector_2.12-10.7.0.jar
get org/mongodb/mongodb-driver-sync/5.1.3/mongodb-driver-sync-5.1.3.jar
get org/mongodb/mongodb-driver-core/5.1.3/mongodb-driver-core-5.1.3.jar
get org/mongodb/bson/5.1.3/bson-5.1.3.jar
get org/mongodb/bson-record-codec/5.1.3/bson-record-codec-5.1.3.jar
ls -la *.jar
