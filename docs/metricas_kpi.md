# Métricas y KPI — el baseline es un claim, no un regalo

> En terminal Linux, la "métrica" es típicamente: GB liberados, MB de RAM recuperados,
> segundos ahorrados, incidentes evitados. La regla es la misma que en proyectos de IA:
> sin baseline verificado y método de medición, la cifra es un deseo.

---

## KPI bien formado = 6 campos

| Campo | Por qué importa | Ejemplo (optimización de disco) |
|---|---|---|
| Métrica + unidad + dirección | Qué se mueve | GB disponibles en `/` ↑ |
| **Baseline** (valor actual HOY) | Sin él no puedes probar mejora | 305 GB (`df -BG`) |
| **Target / umbral de éxito** | Define el GO | ≥ 308 GB tras limpieza |
| **Fuente + método de medición** | Cómo/dónde, misma ventana | `df -BG --output=avail / \| tail -1` |
| Ventana / plazo | Periodo y deadline | Inmediato tras el corrida |
| Dueño del número | Quién responde | Admin del servidor |

Sin los 6 campos, no hay KPI: hay un deseo.

---

## El baseline es un CLAIM — refútalo

Un "antes" asumido fabrica mejoras falsas. **Mide el antes y el después con el mismo
comando, en la misma ventana.** El script `optimizar_equipo.sh` captura ambos y resta:

```bash
DISCO_ANTES=$(df -BG --output=avail / | tail -1 | tr -d 'G ')
# ... limpieza ...
DISCO_DESPUES=$(df -BG --output=avail / | tail -1 | tr -d 'G ')
DISCO_GANADO=$(( DISCO_DESPUES - DISCO_ANTES ))
```

Si `DISCO_GANADO ≤ 0`, lo reporta honestamente en vez de inflar.

---

## Trampa: ventana parcial vs. completa

Comparar una fracción del periodo contra el periodo completo **fabrica mejoras que no
existen**. Mide la señal real sobre la ventana completa.

| Error común | Corrección |
|---|---|
| "Liberé 5 GB" medido a mitad de la corrida | Medir al final de la corrida |
| RAM "recuperada" sin haber medido el antes | Capturar `free -m` antes Y después |
| Comparar `df` antes de que termine el `apt clean` | Esperar a que termine el comando |

---

## Métricas técnicas derivadas del KPI de negocio

Si tu optimización sirve a un objetivo de negocio (p.ej. "evitar que el disco se llene y
caiga el servicio"), define el umbral técnico a partir del costo del error:

> "Mantener ≥ 20 GB libres *porque* por debajo de eso el log rotator falla y el servicio
> se degrada. Un falso negativo (creer que hay espacio) cuesta ~2h de incidente."

Así el umbral (20 GB) no es arbitrario: deriva del impacto. Lo mismo aplica para TTL de
backups: "retener 7 días *porque* el RPO acordado es semanal".

---

## Anti-patrones

- ❌ "Mejoró el rendimiento" sin número.
- ❌ Cifra de "antes" recordada de otra sesión.
- ❌ Reportar solo el mejor corrida (cherry-picking).
- ❌ KPI sin dueño ni ventana.
- ✅ Antes/después con el mismo comando, misma ventana, reportado con signo honesto.
