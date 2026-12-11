#!/usr/bin/env bash
set -e

LIB_PATH="WEB-INF/lib/*"
CLASSES_PATH="WEB-INF/classes"

mkdir -p "$CLASSES_PATH"

echo "Compilando clases Java del backend..."
javac -encoding UTF-8 -d "$CLASSES_PATH" -cp ".:$LIB_PATH" $(find backend -name "*.java")

echo "Compilación finalizada con éxito en $CLASSES_PATH."

