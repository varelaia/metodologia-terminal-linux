#!/bin/bash
#
# Backup con rotación TTL — patrón probado en producción (Ubuntu 24.04).
# Inspirado en los crons reales del ops-center: backup diario con timestamp +
# purga automática de copias > N días + verificación opcional de restore.
#
# Uso:
#   ./backup_rotacion_ttl.sh <ORIGEN> <DESTINO> [TTL_DIAS] [--verify]
#
# Ejemplo:
#   ./backup_rotacion_ttl.sh /opt/miapp/data /var/backups/miapp 7 --verify
#
# Premortem aplicado:
#   - Falla si ORIGEN no existe (no backupar silenciosamente nada).
#   - Marca timestamp ISO para orden cronológico y dedup.
#   - El TTL solo borra DENTRO de DESTINO, nunca fuera (evita rm -rf descuidado).
#   - --verify restaura a /tmp y comprueba integridad (gate de falsabilidad).

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ---------------- Argumentos ----------------
if [ "$#" -lt 2 ]; then
    echo -e "${RED}Uso: $0 <ORIGEN> <DESTINO> [TTL_DIAS] [--verify]${NC}"
    echo "  ORIGEN    Directorio o archivo a respaldar."
    echo "  DESTINO   Carpeta donde se guardan las copias (se crea si no existe)."
    echo "  TTL_DIAS  Días de retención (default 7). Copias más viejas se purgan."
    echo "  --verify  Restaurar la copia nueva a /tmp y verificar integridad."
    exit 1
fi

ORIGEN="$1"
DESTINO="$2"
TTL="${3:-7}"
VERIFY=0
[[ "${4:-}" == "--verify" ]] && VERIFY=1

# ---------------- Premortem: validar ORIGEN ----------------
if [ ! -e "$ORIGEN" ]; then
    echo -e "${RED}✗ ORIGEN no existe: $ORIGEN — abortando (no se backupa silenciosamente).${NC}"
    exit 2
fi

# Blacklist de ORIGEN raíz/sistema. readlink -f resuelve symlinks que escapan.
# Case EXACTO (no prefijo) para no bloquear subdirectorios legítimos como /var/lib/miapp.
ORIGEN_ABS=$(readlink -f "$ORIGEN" 2>/dev/null || echo "$ORIGEN")
case "$ORIGEN_ABS" in
    /|/etc|/proc|/sys|/dev|/home|/root|/boot|/usr|/var|/bin|/sbin|/lib|/lib64)
        echo -e "${RED}✗ ORIGEN rechazado: $ORIGEN_ABS — dir raíz/sistema (respaldo enorme o sensible).${NC}"
        echo -e "${YELLOW}  Usar un subdirectorio específico: /opt/miapp/data, /var/lib/miapp, etc.${NC}"
        exit 4
        ;;
esac

mkdir -p "$DESTINO"
TS=$(date -u '+%Y%m%dT%H%M%SZ')
BASENAME=$(basename "$ORIGEN")
ARCHIVO="$DESTINO/${BASENAME}.${TS}.tar.gz"

# ---------------- Backup ----------------
echo -e "${GREEN}[1/3] Respaldando $ORIGEN → $ARCHIVO${NC}"
tar -czf "$ARCHIVO" -C "$(dirname "$ORIGEN")" "$BASENAME"
TAMANO=$(du -h "$ARCHIVO" | awk '{print $1}')
echo -e "✓ Copia creada (${TAMANO})."

# ---------------- TTL: purga copias viejas (SOLO dentro de DESTINO) ----------------
echo -e "${GREEN}[2/3] Purgando copias > ${TTL} días en $DESTINO${NC}"
# find limitado con -path dentro de DESTINO + patrón del basename para no tocar otros archivos.
PURGADAS=$(find "$DESTINO" -maxdepth 1 -type f -name "${BASENAME}.*.tar.gz" -mtime +"${TTL}" -print -delete | wc -l)
echo -e "✓ ${PURGADAS} copia(s) vieja(s) purgada(s)."

# ---------------- Verify (opcional, gate de falsabilidad) ----------------
if [ "$VERIFY" -eq 1 ]; then
    echo -e "${GREEN}[3/3] Verificando restore en /tmp${NC}"
    TMP=$(mktemp -d)
    tar -xzf "$ARCHIVO" -C "$TMP"
    CONTAR_ORIGEN=$(find "$ORIGEN" -type f | wc -l)
    CONTAR_RESTORE=$(find "$TMP" -type f | wc -l)
    if [ "$CONTAR_ORIGEN" -eq "$CONTAR_RESTORE" ]; then
        echo -e "✓ Restore OK: ${CONTAR_RESTORE} archivos coinciden con el original."
    else
        echo -e "${RED}✗ DISCREPANCIA: origen=${CONTAR_ORIGEN} restore=${CONTAR_RESTORE}. Revisar backup.${NC}"
        rm -rf "$TMP"
        exit 3
    fi
    rm -rf "$TMP"
else
    echo -e "${YELLOW}[3/3] --verify omitido. (Recomendado al menos semanal en cron.)${NC}"
fi

echo -e "${BLUE}Backup completo. Retención: ${TTL} días.${NC}"
