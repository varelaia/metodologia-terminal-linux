# Doctrina CPMAI para Terminal Linux

> **CPMAI** = Cognitive Project Management for AI (PMI). Aplicado aquí al ciclo de vida
> de aprovisionamiento, optimización y operación de un entorno Linux.
> Consolidado de la metodología operativa de Varela Insights.

Mantra: ***small, iterative, data-centric.*** No es waterfall. Vuelves a fases previas cuando hace falta.

---

## Las 6 fases (iterativas, data-centric)

| Fase | Nombre | Decisión clave | En este repo |
|------|--------|----------------|--------------|
| I | Business Understanding | Go/No-Go (3 pilares de feasibility) | `instalar_entorno.sh` define el alcance del entorno |
| II | Data Understanding | ¿Los datos/servicios existen, son accesibles, representativos? | Detección de servicios activos (`ss -tln`) |
| III | Data Preparation | Pipeline de limpieza/etiquetado listo | Exclusiones de directorios sensibles |
| IV | Model Development | Algoritmo/config elegidos | Selección de stack (Node source a/b/c) |
| V | Model Evaluation | ¿Métricas pasan umbral de negocio? | `optimizar_equipo.sh` mide GB/MB recuperados |
| VI | Operationalization | Deploy + monitoreo + retraining | Crons de backup/TTL/restore-verify |

El 80% del esfuerzo es Fases II–III (entender y preparar el entorno), no instalar cosas.

---

## Go/No-Go (Fase I) — 3 pilares

1. **Business Feasibility** — ¿problema claro, ROI estimable, compromiso organizacional?
2. **Data/Context Feasibility** — ¿cantidad, calidad, acceso, representatividad?
3. **Implementation Feasibility** — ¿skills, stack, timeline? ¿Tiene sentido automatizarlo?

**GO** solo si los 3 validan. Falla uno → **Pivot / Re-scope / Kill**, justificado.

En scripts de terminal: si un paso no tiene sentido para tu caso (p.ej. no necesitas Node), el menú interactivo te deja omitirlo. Es un mini-Go/No-Go por componente.

---

## Principios de planeación

- **De-risk primero, no fase-por-orden.** Ataca el supuesto que puede matar la operación (casi siempre: ¿rompo algo crítico?), no la Fase I "porque va primero".
- **Iteración mínima > plan completo.** Define el experimento más barato que valida antes de comprometer las 6 fases.
- **Data-centric.** Un plan que dedica 2 líneas al estado real del sistema y 2 páginas a lo que va a instalar está mal balanceado.
- **Cada fase tiene gate medible.** "Listo para pasar" = criterio numérico o binario verificable, nunca opinión.
- **No inventes cifras.** Si estimas, marca el supuesto. Cifra sin base = plan inválido.
- **Un plan honesto puede ser "NO-GO".** Un plan que siempre dice GO no está planeando, está vendiendo.

---

## 7 Patterns of AI (contexto CPMAI)

| Pattern | Ejemplos |
|---------|----------|
| Hyperpersonalization | Recomendaciones Netflix/Spotify |
| Recognition | Face/image/OCR |
| Conversation & Human Interaction | Chatbots, voice, traducción |
| Patterns & Anomalies | Fraude, predictive maintenance, ciberseguridad |
| Goal-Driven Systems | Optimización logística, planning |
| Autonomous Systems | Vehículos, robots, drones |
| Predictive Analytics | Forecasting, churn, riesgo |

## Las 4 V's

| V | Pregunta |
|---|----------|
| **Volume** | ¿Suficiente data? |
| **Velocity** | ¿Batch o real-time? |
| **Variety** | ¿Estructurado, semi, no estructurado? |
| **Veracity** | ¿Podemos confiar en la data? |

> Para terminal Linux esto se traduce en: ¿cuánto cache/log genero (Volume)? ¿lo limpio batch o en tiempo real (Velocity)? ¿qué tipos (Variety)? ¿los logs/métricas reflejan la realidad o están sesgados (Veracity)?
