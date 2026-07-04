# Scripts — Metodología de Terminal Linux

Scripts interactivos y automatizables para aprovisionar, optimizar y respaldar
un entorno Linux (Ubuntu/Debian), bajo la metodología **CPMAI + Premortem Gates**.

| Script | Fase CPMAI | Qué hace | Premortem |
|---|---|---|---|
| `instalar_entorno.sh` | I (aprovisionamiento) | Instala build tools, git, curl, Node 20 (vía NodeSource) paso a paso. | Menú interactivo antes de modificar el sistema; `sudo -v` upfront. |
| `optimizar_equipo.sh` | V (optimización) | Limpia apt cache, `~/.cache`, npm/yarn; mide GB y MB recuperados antes/después. | Excluye `~/.ssh`, `~/.claude`, `~/.config`, `MasterProject`; omite purga npm/yarn si hay puertos dev activos (`ss -tln`). |
| `backup_rotacion_ttl.sh` | VI (operationalization) | Backup con timestamp + rotación TTL + verificación de restore opcional. | Aborta si el origen no existe; TTL solo dentro del destino; `--verify` restaura a `/tmp` y cuenta archivos. |

## Uso

```bash
# Aprovisionar (interactivo, pide sudo)
chmod +x scripts/instalar_entorno.sh
./scripts/instalar_entorno.sh

# Optimizar (mide antes/después, pregunta antes de purgar)
chmod +x scripts/optimizar_equipo.sh
./scripts/optimizar_equipo.sh

# Backup con retención de 7 días + verificación
chmod +x scripts/backup_rotacion_ttl.sh
./scripts/backup_rotacion_ttl.sh /opt/miapp/data /var/backups/miapp 7 --verify
```

## Patrones de cron recomendados (probados en producción Ubuntu 24.04)

Ver [`docs/patrones_mantenimiento.md`](../docs/patrones_mantenimiento.md) para
crons de backup diario, verificación semanal de restore y limpieza TTL.

## Versiones `.txt` para compartir

[`examples/`](../examples/) contiene copias en texto plano para enviar por
canales de mensajería sin bloqueos de seguridad.
