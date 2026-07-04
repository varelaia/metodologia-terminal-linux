# Premortem Gates — `refutar` / `premortem` / `pre-flight`

> Tres gates con **tiempos verbales distintos**. No confundirlos. Un Go/No-Go que
> no los separa está incompleto.

---

## Regla por tiempo verbal

| Gate | Tiempo | Qué mata | Cuándo |
|------|--------|----------|--------|
| **`refutar`** | Presente | Un *claim heredado* (cifra, "ya funciona/live", dato de otro agente/reporte) | **ANTES** de construir encima |
| **`premortem`** | Futuro | Falla de algo que aún no existe | **ANTES** de soltar el build/deploy |
| **`pre-flight`** | Presente | Supuesto técnico actual (mounts, env, paths, permisos) | **ANTES** de ejecutar |

### `refutar` — es un gate, no un caveat

Antes de reportar/planear sobre un *claim heredado* (una cifra, un "ya funciona", un dato
de otro agente), **intenta refutarlo primero**: re-corre la query, el comando E2E, o la
fuente primaria. El intento de refutar va **ANTES** y bloquea lo que se construye encima.

*Anti-racionalización:* antes de incriminar la herramienta por una falla, refuta la
atribución. Muchas veces la causa raíz fue indisciplina metodológica (no leer, no
premortem), no la capacidad de la herramienta.

**Aplicado a scripts de terminal:** si crees "ya limpié 3 GB" — refútalo: ¿el `df` antes
y después lo confirma, o lo asumiste? El script `optimizar_equipo.sh` mide ambos y
calcula la diferencia por eso.

### `premortem` — imagina la falla futura

Antes de un comando destructivo (purga profunda de disco/RAM), corre un análisis rápido:
¿qué servicio local crítico podría romperse? Ejemplo del script: detecta puertos de dev
activos (3000, 5173, 8080, 8000, 4567) y **omite** purgar npm/yarn si hay procesos vivos.

### `pre-flight` — valida supuestos técnicos actuales

¿El mount existe? ¿Las env vars están seteadas? ¿El path es escribible? ¿Hay permisos?
Ejemplo del script de backup: aborta si `ORIGEN` no existe, en lugar de crear un `.tar.gz` vacío.

---

## Self-premortem (gate final antes de entregar un plan)

Lista las **3 premisas que, si son falsas, invalidan el plan completo** y cómo las
detectarías temprano. Si una premisa es una cifra heredada, márcala para re-validar
(§ `refutar`). No entregues el plan sin este bloque.

Plantilla:
```
Premisa 1: <X es verdad> — se detecta falso si <señal observable Y>.
Premisa 2: ...
Premisa 3: ...
```

---

## Gates cableados vs. encarnados

El self-premortem es la **primera capa** (disciplina del modelo). Pero el gate duro
vive en el **orquestador/cron/CI** — no dejes una falla determinista a tu propia
disciplina. Ejemplos de "cablear" el gate:

- Cron de `restore-verify` semanal: si el backup no restaura, alerta (no esperar a que
  alguien lo descubra en un incidente).
- `set -euo pipefail` en scripts: fallar explícito > fallar silencioso.
- `bash -n` antes de ejecutar un script nuevo.

> Lección (2026-07): tratar la metodología como recordatorio de fondo y operar a ciegas
> generó desvíos evitables (deployar sin leer que un script hace `rm -rf`). La
> metodología debe ser **gate determinista**, no opt-in: lo opt-in se omite bajo presión
> de entrega.
