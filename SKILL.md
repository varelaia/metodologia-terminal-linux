---
name: metodologia-terminal-linux
description: "Instrucciones metodológicas y scripts para configurar, optimizar y respaldar la terminal en Linux/Ubuntu (CPMAI + Premortem Gates). Probado en Ubuntu 24.04."
---

# Metodología de Terminal Linux (CPMAI + Premortem)

Skill con las directrices metodológicas de Varela y los scripts de automatización para
estructurar, optimizar y operar un entorno de desarrollo/servidor en **Linux (Ubuntu/Debian)**.

---

## 1. Estructura de la Skill

*   `SKILL.md` (este archivo): metadatos y objetivos metodológicos cargables por agentes.
*   `scripts/`: scripts ejecutables con gates de seguridad.
    - `instalar_entorno.sh` — aprovisionamiento (build-essential, git, curl, Node 20 vía NodeSource).
    - `optimizar_equipo.sh` — optimización con Premortem Gate; mide GB/MB antes/después.
    - `backup_rotacion_ttl.sh` — backup + rotación TTL + verificación opcional de restore.
*   `docs/`: doctrina y referencia.
    - `doctrina_cpmai.md` — 6 fases, Go/No-Go, 7 patterns, 4 V's.
    - `premortem_gates.md` — gates `refutar` (presente) / `premortem` (futuro) / `pre-flight`.
    - `patrones_mantenimiento.md` — crons de backup/restore/TTL probados en producción.
    - `metricas_kpi.md` — baseline como claim, ventana parcial vs completa.
*   `examples/`: versiones `.txt` para distribución segura por mensajería.

> **Multiplataforma:** si operas macOS, usa el repo hermano `metodologia-terminal-macos`.

---

## 2. Directrices de uso

### 2.1 Aprovisionamiento (Fase I)
Usa `instalar_entorno.sh` (guiado, interactivo). Respeta la decisión de stack del usuario:
el menú Node (NodeSource / repo Ubuntu / omitir) es un mini-Go/No-Go por componente.

### 2.2 Optimización recurrente (Fase V)
`optimizar_equipo.sh` ejecuta los gates:
1. **Premortem Gate:** detecta puertos dev activos (`ss -tln`) y **omite** purgar npm/yarn
   si hay procesos vivos. Excluye `~/.ssh`, `~/.claude`, `~/.config`, repos y datos de agentes.
2. **Falsabilidad:** mide `df -BG` y `free -m` antes/después con el mismo comando, reporta
   la diferencia con signo honesto (incluso si es 0 o negativa).

### 2.3 Backup y operationalization (Fase VI)
`backup_rotacion_ttl.sh` con `--verify` es el gate cableado: restaurar a `/tmp` y comparar
conteo de archivos. **Backup sin restore-verify = deudor técnico.**

### 2.4 Gates por tiempo verbal (obligatorios)
- **`refutar` (presente):** toda cifra heredada (GB libres, "ya funciona") se re-mide antes
  de construir/reportar encima.
- **`premortem` (futuro):** antes de purga profunda o deploy, imagina qué servicio crítico
  se rompe y mitígalo.
- **`pre-flight` (presente):** valida mounts/paths/permisos antes de ejecutar.

### 2.5 Gate de Arranque (paso 0 obligatorio)
Antes de operar un sistema: lee su `CLAUDE.md`, `docs/` y memoria relevante. Cruza la
memoria contra la fuente real (`refutar` si hay duda). Solo después de leer, actuar.

---

## 3. Lecciones cableadas

- *No opt-in:* la metodología es gate determinista. Lo opt-in se omite bajo presión.
- *Anti-racionalización:* antes de culpar a la herramienta, refuta la atribución; muchas
  veces la raíz fue indisciplina (no leer, no premortem).
- *Cablear > recordar:* `set -euo pipefail`, `bash -n`, cron de restore-verify semanal.
