# Patrones de mantenimiento Linux (probados en producción)

> Patrones extraídos de un ops-center real en **Ubuntu 24.04 LTS**. Los nombres de
> servicios/clientes fueron genéricos; las estructuras de cron son las que corren en
> producción.

---

## 1. Backup diario con rotación TTL

**Cuándo:** diario, madrugada (02:00–04:00, ventana de baja carga).

```cron
# Backup diario de DB + estado de app, 02:00
0 2 * * * /opt/miapp/scripts/backup-db.sh >> /var/log/miapp-backup.log 2>&1
```

El script `backup_rotacion_ttl.sh` de este repo implementa el patrón con TTL configurable
y verificación opcional:

```cron
# Backup de datos de app con retención de 7 días
0 2 * * * /opt/metodologia-terminal-linux/scripts/backup_rotacion_ttl.sh /opt/miapp/data /var/backups/miapp 7 >> /var/log/miapp-backup.log 2>&1
```

**Premortem del patrón:** el TTL solo borra dentro de `DESTINO` y con patrón de nombre,
nunca `rm -rf` descuidado. Si el origen no existe, aborta (no genera backup vacío silencioso).

---

## 2. Verificación semanal de restore (gate cableado)

**Cuándo:** semanal, Domingo 05:00. **Es el gate más importante.**

Un backup que nunca restauraste no es un backup: es una esperanza. Verificar el restore
es el gate que convierte la esperanza en evidencia.

```cron
# Restore verification semanal — Domingo 05:00
0 5 * * 0 /opt/miapp/scripts/backup-test.sh >> /var/log/miapp-backup-test.log 2>&1
```

Usa `backup_rotacion_ttl.sh --verify` para restaurar la copia más reciente a `/tmp`,
contar archivos y comparar contra el original. Discrepancia → exit code no-cero → alerta.

---

## 3. Limpieza TTL de locks/estado (previene zombie accumulation)

**Cuándo:** diario, 03:00. Limpia locks/auditorías abandonados >24h.

```cron
0 9 * * * /opt/miapp/scripts/cleanup-locked.sh >> /var/log/miapp-cleanup.log 2>&1
```

Patrón de purga TTL seguro:
```bash
# Solo archivos que coinciden el patrón, solo mayores a N días, solo bajo la raíz esperada
find /var/lib/miapp/locks -maxdepth 1 -type f -name "*.lock" -mtime +1 -print -delete
```

**Premortem:** `-maxdepth 1` + `name` + path absoluto limitan el daño si una variable
se resuelve mal. Nunca `find / ... -delete`.

---

## 4. Optimización de disco (mensual o bajo demanda)

```cron
# Primer sábado del mes, 03:30 — limpieza profunda con premortem
30 3 1-7 * 6 test $(date +\%u) -eq 6 && /opt/metodologia-terminal-linux/scripts/optimizar_equipo.sh --yes >> /var/log/optimizacion.log 2>&1
```

> Nota: `optimizar_equipo.sh` es interactivo por diseño. Para cron, filtra la confirmación
> o crea una variante `--yes` no-interactiva que mantenga los gates de exclusión.

---

## Evidencia real (Ubuntu 24.04, ops-center)

| Cacho limpiable | Tamaño observado |
|---|---|
| `/var/cache/apt/archives` | 110 MB |
| `~/.cache` (sin tocar config/agentes) | hasta 6.9 GB |

→ El script `optimizar_equipo.sh` típicamente libera **1–6 GB** por corrida sin tocar
datos de agentes ni llaves.

---

## Reglas de oro

1. **Cada cron loguea a `/var/log/`** con nombre explícito — silencio = no monitoreable.
2. **Backup sin restore-verify = deudor técnico.** Cablea el gate, no lo dejes a disciplina.
3. **`-mtime +N` con `-maxdepth 1` y `name`** — limita el radio de daño de cualquier purge.
4. **Ventana de baja carga** (02:00–05:00) para evitar competir con servicios productivos.
5. **Distintas cargas en horas distintas** — no apilar 4 crons a las 03:00.
