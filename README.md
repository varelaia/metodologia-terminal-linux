# Metodología de Terminal Linux (CPMAI + Premortem)

Metodología, scripts y patrones para **configurar, optimizar y operar** un entorno de
desarrollo/servidor en **Linux (Ubuntu/Debian)**, bajo los principios **CPMAI** (Cognitive
Project Management for AI, PMI) y **Premortem Gates**.

Probado en producción sobre **Ubuntu 24.04 LTS**.

> Repo hermano de [`-metodologia-terminal-macos`](https://github.com/varelaia/-metodologia-terminal-macos)
> (variantes para macOS/Homebrew).

---

## ¿Qué contiene?

```
metodologia-terminal-linux/
├── README.md                      ← este archivo
├── SKILL.md                       ← skill cargable por Claude Code / agentes
├── scripts/
│   ├── instalar_entorno.sh        ← aprovisionamiento (apt + NodeSource)
│   ├── optimizar_equipo.sh        ← optimización con Premortem Gate (mide antes/después)
│   ├── backup_rotacion_ttl.sh     ← backup + rotación TTL + restore-verify
│   └── README.md
├── docs/
│   ├── doctrina_cpmai.md          ← 6 fases, Go/No-Go, 7 patterns, 4 V's
│   ├── premortem_gates.md         ← refutar / premortem / pre-flight
│   ├── patrones_mantenimiento.md  ← crons de backup/restore/TTL probados
│   └── metricas_kpi.md            ← baseline como claim, ventana parcial vs completa
└── examples/                      ← versiones .txt para compartir sin bloqueo
```

---

## Instalación como skill (Claude Code)

```bash
mkdir -p ~/.claude/skills/metodologia-terminal-linux
cp -R SKILL.md scripts docs examples ~/.claude/skills/metodologia-terminal-linux/
```

Reinicia Claude Code y la skill aparecerá como `/metodologia-terminal-linux`.

---

## Uso rápido

```bash
# Aprovisionar entorno (interactivo, pide sudo)
chmod +x scripts/instalar_entorno.sh && ./scripts/instalar_entorno.sh

# Optimizar y limpiar (mide GB/MB recuperados)
chmod +x scripts/optimizar_equipo.sh && ./scripts/optimizar_equipo.sh

# Backup con retención 7 días + verificación de restore
chmod +x scripts/backup_rotacion_ttl.sh
./scripts/backup_rotacion_ttl.sh /opt/miapp/data /var/backups/miapp 7 --verify
```

---

## Doctrina (resumen)

- **De-risk primero.** Ataca el supuesto que puede matar la operación, no el paso "por orden".
- **Premortem Gate.** Antes de cualquier purga, excluye directorios sensibles y omite
  limpiezas de entornos activos (servidores dev en puertos vigilados).
- **Falsabilidad.** Toda métrica (GB liberados, RAM recuperada) se mide antes/después con
  el mismo comando. El baseline es un *claim* que se refuta, no un dato regalado.
- **Gates cableados > disciplina.** El `restore-verify` semanal es el gate que convierte
  "tengo backup" en "tengo backup que restaura".

Ver [`docs/`](docs/) para el detalle.

---

## Filosofía

> La metodología debe ser **gate determinista**, no opt-in: lo opt-in se omite bajo
> presión de entrega. Métrica de éxito: ≤1 desvío evitable por intervención.

---

## Licencia

MIT — ver [`LICENSE`](LICENSE). Úsalo, adáptalo, compártelo.

## Créditos

- **Doctrina CPMAI** consolidada de `CpmaiExpert` (agente interno, ops-center Mandalore / Varela Insights).
- **Scripts** conceptualmente basados en el repo hermano [`-metodologia-terminal-macos`](https://github.com/varelaia/-metodologia-terminal-macos) (de Yarely Varela), re-escritos desde cero para Linux/Ubuntu (`apt`, `ss`, `free`, `~/.cache`).
- **Patrones de mantenimiento** extraídos de crons reales en producción (Ubuntu 24.04), genéricos (nombres de servicio anonimizados).
