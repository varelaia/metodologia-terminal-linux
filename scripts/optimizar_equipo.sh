#!/bin/bash

# Script Metodológico de Optimización y Limpieza para Ubuntu/Debian Linux (CPMAI + Premortem)
# Adaptación de optimizar_equipo.sh (macOS) a apt / ss / free / XDG cache.
# Premortem Gate: mide antes/después, excluye directorios sensibles y omite purga de
# cachés de desarrollo si hay procesos activos en puertos vigilados.

# Colores para salida en terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Detener en errores de cálculo críticos (no en find, que puede dar permisos)
set -o pipefail

# ---------------- Parse de flags ----------------
# --yes      : no pedir confirmaciones (para cron). Sigue respetando gates de exclusión.
# --dry-run  : solo reportar qué haría, no ejecutar operaciones destructivas.
YES=0
DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --yes|-y) YES=1 ;;
        --dry-run) DRY_RUN=1 ;;
    esac
done

echo -e "${BLUE}======================================================================${NC}"
echo -e "${BLUE}  OPTIMIZADOR METODOLÓGICO DE LINUX (CPMAI + PREMORTEM GATE)          ${NC}"
echo -e "${BLUE}======================================================================${NC}"

# ------------------------------------------------------------------------------
# FASE 1: MEDICIÓN INICIAL (Falsabilidad y Veracidad de Datos)
# ------------------------------------------------------------------------------
echo -e "${GREEN}[FASE 1/4] Capturando métricas del sistema (Antes)...${NC}"

# Espacio en disco disponible en / (en GB, entero)
DISCO_ANTES=$(df -BG --output=avail / | tail -1 | tr -d 'G ')
echo -e "✓ Espacio en disco disponible: ${DISCO_ANTES} GB"

# Memoria RAM disponible (columna available de free, en MB)
RAM_ANTES=$(free -m | awk '/Mem:/ {print $7}')
echo -e "✓ Memoria RAM disponible: ${RAM_ANTES} MB"

# ------------------------------------------------------------------------------
# FASE 2: GATES DE SEGURIDAD PREMORTEM (Go / No-Go)
# ------------------------------------------------------------------------------
echo -e "\n${GREEN}[FASE 2/4] Ejecutando análisis de riesgos en vivo (Premortem Gate)...${NC}"

# Control A.6 (Bloqueo Duro): el script SOLO opera sobre ~/.cache (find -maxdepth 1 ahí),
# por lo que nunca toca .ssh/.gnupg/.claude/.config ni repos — no están bajo ~/.cache.
# Se documenta por transparencia; la defensa real es el alcance acotado del find.
echo -e "✓ Alcance limitado a ~/.cache — .ssh/.gnupg/.claude/.config/repos intocables (no están bajo ~/.cache)."

# Detectar servidores locales o procesos de desarrollo activos (ss viene de iproute2)
PUERTOS_ACTIVOS=$(ss -tln 2>/dev/null | grep -E ':(3000|5173|8080|8000|4567)\b' || true)
if [ -n "$PUERTOS_ACTIVOS" ]; then
    echo -e "${YELLOW}⚠️  ADVERTENCIA: Se detectaron puertos de desarrollo activos:${NC}"
    echo "$PUERTOS_ACTIVOS" | head -n 3
    echo -e "${YELLOW}VEREDICTO: GO-CON-CONDICIONES. No se purgarán cachés de entornos activos.${NC}"
    OMITIR_ENTORNOS=true
else
    echo -e "✓ No se detectaron entornos de desarrollo activos en puertos vigilados."
    OMITIR_ENTORNOS=false
fi

if [ "$YES" -eq 1 ]; then
    echo -e "\n${YELLOW}Modo --yes: procediendo sin confirmación (cron-friendly).${NC}"
else
    echo -e "\n${YELLOW}¿Deseas proceder con la optimización metodológica? (s/n)${NC}"
    read -r RESPUESTA
    if [[ "$RESPUESTA" != "s" && "$RESPUESTA" != "S" ]]; then
        echo -e "${RED}Optimización cancelada por el usuario. Saliendo...${NC}"
        exit 0
    fi
fi

# ------------------------------------------------------------------------------
# FASE 3: EJECUCIÓN DE OPTIMIZACIÓN Y LIMPIEZA
# ------------------------------------------------------------------------------
echo -e "\n${GREEN}[FASE 3/4] Ejecutando tareas de limpieza selectiva...${NC}"

# 3.1. Limpieza de apt (equiv. brew cleanup) — requiere sudo
if command -v apt-get &>/dev/null; then
    if [ "$DRY_RUN" -eq 1 ]; then
        echo -e "${YELLOW}-> [dry-run] se ejecutaría: apt-get clean / autoclean / autoremove --purge${NC}"
    else
        echo -e "-> Limpiando caché de paquetes apt y dependencias huérfanas..."
        sudo apt-get clean
        sudo apt-get autoclean -y
        sudo apt-get autoremove --purge -y
        echo -e "✓ apt limpio."
    fi
else
    echo -e "-> apt no detectado, omitiendo paso."
fi

# 3.2. Limpieza de cachés de usuario (~/.cache, excluyendo subdirectorios sensibles)
# Premortem: NUNCA borrar .config, llaves ni datos de agentes. Solo ~/.cache.
# Allowlist precisa de subdirectorios cuyo borrado ROMPE apps (NO incluye pip/yarn,
# que son caches seguras de limpiar).
PROTEGIDOS_CACHE="jetbrains vscode-codium mozilla firefox google-chrome BraveSoftware chromium claude gemini yandex"
CACHE_A_BORRAR=()
if [ -d "$HOME/.cache" ]; then
    echo -e "-> Escaneando ~/.cache (conservando datos de agentes y apps)..."
    while IFS= read -r entry; do
        name=$(basename "$entry")
        protegido=0
        for p in $PROTEGIDOS_CACHE; do
            case "$name" in
                *"$p"*) protegido=1 ;;
            esac
        done
        [ "$protegido" -eq 0 ] && CACHE_A_BORRAR+=("$entry")
    done < <(find "$HOME/.cache" -mindepth 1 -maxdepth 1 2>/dev/null)

    echo -e "   Subdirectorios a purgar (${#CACHE_A_BORRAR[@]}):"
    for e in "${CACHE_A_BORRAR[@]}"; do echo -e "     - $(basename "$e")"; done

    if [ "$DRY_RUN" -eq 1 ]; then
        echo -e "${YELLOW}   [dry-run] No se borró nada. Re-ejecuta sin --dry-run para aplicar.${NC}"
    else
        for entry in "${CACHE_A_BORRAR[@]}"; do
            rm -rf "$entry" 2>/dev/null
        done
        echo -e "✓ ~/.cache depurado de forma segura."
    fi
else
    echo -e "-> ~/.cache no existe, omitiendo paso."
fi

# 3.3. Limpieza de cachés de entornos de desarrollo (solo si no hay procesos activos)
if [ "$OMITIR_ENTORNOS" = false ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
        echo -e "${YELLOW}-> [dry-run] se ejecutaría: npm cache clean / yarn cache clean${NC}"
    else
        echo -e "-> Purgando cachés temporales de NPM y Yarn..."
        if command -v npm &>/dev/null; then npm cache clean --force &>/dev/null; fi
        if command -v yarn &>/dev/null; then yarn cache clean &>/dev/null; fi
        echo -e "✓ Entornos de desarrollo limpiados."
    fi
else
    echo -e "-> Entornos activos detectados. ${YELLOW}Omitiendo limpieza NPM/Yarn por seguridad.${NC}"
fi

# 3.4. Liberar memoria RAM inactiva (opcional — Linux gestiona bien la RAM por defecto)
if [ "$YES" -eq 1 ]; then
    echo -e "\n${YELLOW}Modo --yes: saltando drop_caches (no se ejecuta en cron para evitar spike I/O).${NC}"
    PURGAR_RAM="n"
else
    echo -e "\n${YELLOW}¿Deseas liberar page cache/dentries/inodes? (drop_caches, requiere sudo) (s/n)${NC}"
    echo -e "${YELLOW}Nota: Linux normalmente no necesita esto. Solo útil tras procesos pesados.${NC}"
    read -r PURGAR_RAM
fi
if [[ "$PURGAR_RAM" == "s" || "$PURGAR_RAM" == "S" ]]; then
    # Gate: detectar DBs de estado activas (host o container).
    # drop_caches con DB activa causa spike de I/O y queries lentas en producción.
    DB_PROCS=$(pgrep -x -d ' ' 'postgres|mysqld|mariadbd|redis-server|mongod' 2>/dev/null || true)
    DB_DOCKER=""
    if command -v docker &>/dev/null; then
        DB_DOCKER=$(docker ps --format '{{.Image}}' 2>/dev/null | grep -iE 'postgres|mysql|maria|redis|mongo' || true)
    fi
    if [ -n "$DB_PROCS" ] || [ -n "$DB_DOCKER" ]; then
        echo -e "${RED}✗ ABORTADO: drop_caches con DB activa causa spike de I/O y queries lentas.${NC}"
        [ -n "$DB_PROCS" ] && echo -e "${RED}  Procesos host: $DB_PROCS${NC}"
        [ -n "$DB_DOCKER" ] && echo -e "${RED}  Containers: $(echo "$DB_DOCKER" | tr '\n' ' ')${NC}"
        echo -e "${YELLOW}  Si aun así quieres proceder, libera manualmente: sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'${NC}"
    else
        echo -e "-> Sincronizando y liberando caches (echo 3 > /proc/sys/vm/drop_caches)..."
        sync
        sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
        echo -e "✓ Caches del kernel liberadas."
    fi
else
    echo -e "-> Liberación de RAM omitida (recomendado en uso normal)."
fi

# ------------------------------------------------------------------------------
# FASE 4: MEDICIÓN DE IMPACTO Y RESULTADOS (Falsabilidad comprobada)
# ------------------------------------------------------------------------------
echo -e "\n${GREEN}[FASE 4/4] Calculando impacto de la optimización (Después)...${NC}"

DISCO_DESPUES=$(df -BG --output=avail / | tail -1 | tr -d 'G ')
DISCO_GANADO=$(( DISCO_DESPUES - DISCO_ANTES ))

RAM_DESPUES=$(free -m | awk '/Mem:/ {print $7}')
RAM_GANADA=$(( RAM_DESPUES - RAM_ANTES ))

echo -e "\n${BLUE}======================================================================${NC}"
echo -e "  INFORME DE MÉTRICAS DE OPTIMIZACIÓN                                  "
echo -e "${BLUE}======================================================================${NC}"
echo -e "Espacio en Disco Liberado: ${GREEN}${DISCO_GANADO} GB${NC}  (Antes: ${DISCO_ANTES} GB | Ahora: ${DISCO_DESPUES} GB)"
if [ "$RAM_GANADA" -gt 0 ]; then
    echo -e "Memoria RAM Disponible:    ${GREEN}+${RAM_GANADA} MB${NC}  (Antes: ${RAM_ANTES} MB | Ahora: ${RAM_DESPUES} MB)"
else
    echo -e "Memoria RAM Disponible:    ${GREEN}${RAM_DESPUES} MB${NC}  (sin variación significativa)"
fi
echo -e "${BLUE}======================================================================${NC}"
echo -e "✓ Proceso finalizado. Evidencia mostrada en consola.\n"
