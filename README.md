<p align="center"><img src="assets/banner.svg" alt="metodologia-terminal-linux — Varela Insights" width="100%"></p>
<p align="center">
  <img src="https://img.shields.io/badge/ubuntu-24.04-0a0e1a?style=flat-square" alt="Ubuntu">
  <img src="https://img.shields.io/badge/license-MIT-22c55e?style=flat-square" alt="MIT">
  <a href="https://www.varelainsights.com/"><img src="https://img.shields.io/badge/by-Varela%20Insights-6aa0ff?style=flat-square" alt="Varela Insights"></a>
</p>

# Metodología de Terminal Linux (CPMAI + Premortem)

Metodología, scripts y patrones para **configurar, optimizar y operar** un entorno de
desarrollo/servidor en **Linux (Ubuntu/Debian)**, bajo los principios **CPMAI** (Cognitive
Project Management for AI, PMI) y **Premortem Gates**.

Probado en producción sobre **Ubuntu 24.04 LTS**.

> Repo hermano de [`-metodologia-terminal-macos`](https://github.com/varelaia/-metodologia-terminal-macos)
> (variantes para macOS/Homebrew).

---


## Ruta corta para terminales de IA

Elige [Claude Code](https://github.com/varelaia/Claude-Installer), [Antigravity](https://github.com/varelaia/antigravity-installer), [Codex](https://developers.openai.com/codex/cli/) o [GLM](https://github.com/varelaia/glm-cli). Los instaladores de Claude y Antigravity descargan clientes nativos. Node es opcional para proyectos JavaScript.

En escritorio, Antigravity puede usar el servicio de secretos de la sesión. Por SSH, verifica que el usuario tenga una sesión D-Bus y un llavero disponibles antes de iniciar el cliente. Un terminal remoto puede mostrar la versión aunque todavía falte autenticar. En WSL comprueba también la distribución y el usuario con la [guía de Ubuntu](https://github.com/varelaia/ubuntu-wsl2-guide).

Comprueba el cliente instalado con `claude --version`, `agy --version` o `codex --version`. Después inicia sesión y pide una respuesta breve para verificar la cuenta. Puedes instalar los [skills públicos en español](https://github.com/varelaia/claude-skills-public) sobre la misma cuenta.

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

## Scope y ecosistema

**Este repo es un slice** del ecosistema CPMAI: la capa de **terminal Linux** (aprovisionamiento, optimización, backup). No intenta ser la metodología completa — los gates de orquestación y gobernanza viven en skills separadas y se *referencian*, no se duplican aquí.

**Lo que cubre este repo:**
- Doctrina CPMAI (6 fases, Go/No-Go, gates `refutar`/`premortem`/`pre-flight`).
- Scripts operativos para Ubuntu/Debian.
- Patrones de mantenimiento probados en producción.

**Skills del ecosistema CPMAI (no incluidas aquí):**

| Skill | Función |
|---|---|
| `planteamiento` | Gate de entrada: define problema + root cause (Fase I) |
| `clarifica-una-a-una` | Requisitos iterados, una pregunta a la vez |
| `spec` | Especificación antes de build (Definition of Ready) |
| `pre-flight` | Valida supuestos técnicos actuales (mounts, env, paths) |
| `premortem` | Fracaso prospectivo antes de shipping/deploy |
| `e2e` | Gate de salida (Definition of Done) |
| `refutar` | Mata un claim/cifra antes de construir encima |
| `sprint` | Conductor que encadena todos los gates en orden canónico |
| `decision-matrix` | Elección multicriterio ponderada |
| `palanca` | Leverage (Theory of Constraints + Pareto 80/20) |
| `lean` / `lean-text` | Eliminar desperdicio en infra/código y prosa |
| `iso-42001-aims` | Gobernanza ISO/IEC 42001 |
| `orchestration-autonomy-tiers` | Niveles T0/T1/T2 de autonomía |

Si tu sistema no tiene esos skills, el embudo se reduce a lo que este repo sí documenta (`refutar`/`premortem`/`pre-flight` en [`docs/premortem_gates.md`](docs/premortem_gates.md)).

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
