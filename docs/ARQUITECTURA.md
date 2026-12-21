# Arquitectura

## Principios

- **Los datos se editan sin tocar código.** Valores de balance, objetos, propietarios, barrios y misiones viven en `data/*.json`.
- **La lógica pura no depende de nodos.** `Inventory`, `Progression`, `ObjectiveTracker` y `SaveSchema` son `RefCounted` y se prueban de forma unitaria.
- **La interfaz no decide nada.** `Hud` muestra el estado y emite intenciones (señales); `MissionController` decide.
- **El progreso permanente nunca depende de una misión.** Un intento se aplica al guardado una sola vez, al terminar (`run_id` evita aplicarlo dos veces).

## Autoloads

| Nombre | Archivo | Rol |
|---|---|---|
| `InputSetup` | `autoload/input_setup.gd` | Registra las acciones de teclado |
| `GameData` | `autoload/game_data.gd` | Carga los JSON de `data/` (solo lectura) |
| `SaveManager` | `autoload/save_manager.gd` | Escritura segura: archivo temporal → verificación → reemplazo; conserva un `.bak` |
| `GameState` | `autoload/game_state.gd` | Dinero, estrellas, desbloqueos, mejoras y ajustes; usa `Progression` |
| `Sfx` | `autoload/sfx.gd` | Efectos de sonido provisorios sintetizados |

## Misión

`scenes/mission/mission.tscn` → `MissionController`:

1. `HouseBuilder` crea un **TileMapLayer** con pisos y paredes a partir del `layout` ASCII de la misión, agrega los **muebles** (`Furniture`, `StaticBody2D`) y **hornea la navegación** (`NavigationRegion2D`) a partir de las colisiones, con radio de agente 20 px.
2. Coloca objetos (`Stealable`, `Area2D`) en uno de sus puntos válidos (`spots`); el objetivo principal siempre aparece.
3. Crea al ladrón (`Player`, `CharacterBody2D`) con la cámara (suavizado + límites de la casa) y a los propietarios (`HouseOwner`, `CharacterBody2D` + `NavigationAgent2D`).
4. Espera a que el mapa de navegación esté sincronizado antes de mover a los NPC.
5. Controla temporizador, objetivos, inventario (pausa la simulación), pausa, escape y resultados.

Capas de colisión (`scripts/core/layers.gd`): paredes, muebles, jugador, NPC, interactuables y bloqueadores de visión (paredes y muebles altos).

## IA de propietarios

`scripts/ai/house_owner.gd`: máquina de estados finitos.

```
RUTINA ──(lo ve: sospecha ≥ 0.25 / oye ruido)──► SOSPECHA ──► INVESTIGACIÓN ──► REGRESO ──► RUTINA
   │                                                │
   └────────────(sospecha = 1)──────────────────────┴──► PERSECUCIÓN ──(lo pierde)──► BÚSQUEDA ──► REGRESO
```

- **Visión:** cono (alcance y ángulo por personaje) + raycast contra la capa `VISION_BLOCK`: no ven a través de paredes. A menos de 56 px lo "sienten" aunque esté de espaldas.
- **Detección progresiva:** la sospecha sube más rápido de cerca y si el ladrón corre, y más lento si camina en silencio. Indicadores: `?` blanco (sospecha), `?` amarillo (investigación/búsqueda), `!` rojo (persecución), barra de sospecha y `Zzz` dormido.
- **Oído:** radio de ruido según el modo del ladrón (silencio/caminar/correr/robar); las paredes lo reducen y dormido se oye menos.
- **Rendimiento:** percepción cada 0,1 s (no en cada frame) y se omite si el ladrón está a más de 900 px.
- Rutinas con duración aleatoria dentro de un rango (variación entre partidas).

## Arte y sonido provisorios

Todo se dibuja por código (`_draw`) y los sonidos se sintetizan al iniciar: no hay recursos de terceros. Reemplazarlos en la Fase 5 no cambia la lógica (ver `assets/README.md`).

## Exportación a Android (pendiente, Fase 5)

- Renderizador `gl_compatibility` (máxima compatibilidad en gama media/baja).
- Orientación horizontal con sensor; el botón "atrás" de Android pausa la misión.
- Al crear el preset de exportación, agregar `data/*.json` en **Filtros para exportar archivos no-recurso** (los JSON no son recursos de Godot).
