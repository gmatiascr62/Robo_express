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
| `Music` | `autoload/music.gd` | Tres capas de música sincronizadas (bus `Music`), fundido de 0,8 s entre estados |
| `Billing` | `autoload/billing.gd` | Compra única "quitar anuncios" con Google Play Billing (solo Android con el plugin); restaura al iniciar |
| `Lang` | `autoload/lang.gd` | Idioma: carga `data/i18n/en.json` y elige español o inglés según el teléfono o Ajustes |

## Idiomas

El texto original está en español (código y `data/`). `Loc.t("texto")` (`scripts/core/loc.gd`)
devuelve el inglés de `data/i18n/en.json` cuando el idioma es inglés. Ajuste `language`:
`auto` (por defecto: español si el teléfono está en español, si no inglés), `es` o `en`.
Al agregar o cambiar un texto: envolverlo en `Loc.t(...)` (los de `data/` se traducen solos) y
correr `python3 tools/i18n/extract.py`, que lista los textos sin traducir; el test
`test_i18n.gd` falla si falta alguno o si no coinciden los `%d`/`%s`.

## Misión

`scenes/mission/mission.tscn` → `MissionController`:

1. `HouseBuilder` crea un **TileMapLayer** con pisos y paredes a partir del `layout` ASCII de la misión, agrega los **muebles** (`Furniture`, `StaticBody2D`) y **hornea la navegación** (`NavigationRegion2D`) a partir de las colisiones, con radio de agente 20 px.
2. Coloca objetos (`Stealable`, `Area2D`) en uno de sus puntos válidos (`spots`); el objetivo principal siempre aparece.
3. Crea al ladrón (`Player`, `CharacterBody2D`) con la cámara (suavizado + límites de la casa) y a los propietarios (`HouseOwner`, `CharacterBody2D` + `NavigationAgent2D`).
4. Espera a que el mapa de navegación esté sincronizado antes de mover a los NPC.
5. Controla temporizador, objetivos, inventario (pausa la simulación), pausa, escape y resultados.

6. `ThreatCoordinator` (`scripts/missions/threat_coordinator.gd`) crea y coordina todas las amenazas: dueños, perros, cámaras, alarma, luces y eventos. `MissionController` solo escucha sus señales (`player_discovered`, `player_caught`, `toast`, `alarm_changed`, `lights_changed`).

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

## Sistemas de la Fase 2

| Sistema | Archivo | Notas |
|---|---|---|
| Escondites | `scripts/objects/hiding_spot.gd` | `Area2D` hijo de un mueble con `"hide": true`. Si un dueño ve al ladrón esconderse, pasa a INSPECCIÓN y lo atrapa al abrirlo. Escondido no puede ser capturado en persecución. |
| Puertas | `scripts/objects/door.gd` | No sólidas. Un sensor las abre; se cierran 1 s después de quedar libres. Cerradas están en `VISION_BLOCK`. Abrirlas genera ruido (radio 70). |
| Perros | `scripts/ai/dog.gd` | Estados DORMIDO, PATRULLA, ALERTA, LADRIDO, PERSECUCIÓN, ENFRIAMIENTO, REGRESO. Perfiles en `characters.json` (`dogs`). El ladrido alerta a los dueños dentro de `bark_radius`. |
| Cámaras | `scripts/security/security_camera.gd` | Fija o de barrido. Detección en 2 s, decae 0,35/s, raycast contra paredes. Al completarse pide la alarma. |
| Alarma | `scripts/security/alarm_system.gd`, `alarm_light.gd` | 10 s activa, 12 s de enfriamiento. Los dueños investigan con urgencia el punto de origen. |
| Eventos | `scripts/missions/event_director.gd` | `plan()` es estático y determinista con semilla (se prueba unitariamente). Efectos aplicados por `ThreatCoordinator` (corte de luz: visión ×0,55 y cámaras apagadas; teléfono/visita/despertador: distracción; cambio de habitación). |
| Música | `autoload/music.gd` | `pick_state(chase, suspicion)` → persecución > sospecha > sigilo; se evalúa en cada frame de física. |

Estados nuevos del dueño: INSPECCIÓN (revisa un escondite) y DISTRACCIÓN (atiende un evento, muestra "...").

## Progresión y pantallas (Fase 3)

- `Progression` (puro, probado unitariamente): estrellas, premios únicos, desbloqueo de la misión siguiente, compra de mejoras (`buy_upgrade`, `upgrade_price`) y desbloqueo de barrios por estrellas.
- `GameState` envuelve el guardado: `buy_upgrade`, `set_volume`, `is_neighborhood_unlocked`, `missions_in`.
- Pantallas en `scenes/ui/` con base común `ScreenBase` (`scripts/ui/screen_base.gd`: fondo, VOLVER, dinero y estrellas, avisos, botón atrás de Android):
  - `neighborhoods.tscn` — pestañas de barrios, tarjetas de misión y ficha con objetivos.
  - `shop.tscn` — tres mejoras con nivel, efecto actual/siguiente y precio.
  - `settings.tscn` — volúmenes (se aplican al mover y se guardan al soltar) y borrar progreso.
- Las misiones se ordenan en `data/missions/index.json`; cada una indica su barrio y número.

## Anuncios (Fase 4)

- `AdManager` (autoload) es lo único que usan las pantallas: `can_offer_rewarded()`,
  `show_rewarded(placement, amount, on_done)`, `maybe_show_interstitial(then)`, `on_mission_finished()`,
  `can_change_consent()`/`change_consent()`.
- Backends `AdProvider` (interfaz con señales) → `AdMobProvider` (Android + plugin Poing),
  `MockAdProvider` (simulado, depuración), base (desactivado).
- Reglas puras en `AdPolicy`; estado en el bloque `ads` del guardado (v2).
- `MissionController` registra cada misión terminada y pasa por `maybe_show_interstitial` al salir
  de resultados; `RewardedOffer` es el botón de la oferta.
- Exportación: `addons/robo_admob/` (plugin de exportación propio) agrega las AAR del plugin y el
  App ID al manifiesto solo si las librerías están presentes (preset "Android AdMob", Gradle).
- Detalle en `docs/ANUNCIOS.md`.

## Arte y sonido provisorios

Todo se dibuja por código (`_draw`) y los sonidos se sintetizan al iniciar: no hay recursos de terceros. Reemplazarlos en la Fase 5 no cambia la lógica (ver `assets/README.md`).

## Exportación a Android

- Renderizador `gl_compatibility` (máxima compatibilidad en gama media/baja).
- Orientación horizontal con sensor; el botón "atrás" de Android pausa la misión.
- Los presets incluyen `data/*.json` y `data/licenses/*.txt` como archivos no-recurso.
- Presets: **Android** (APK sin SDK de anuncios), **Android AdMob** (Gradle, APK con SDK de prueba),
  **Android Release** (Gradle, AAB, `targetSdk` 36). Ver `docs/PUBLICACION.md`.
- Misiones: un JSON por misión en `data/missions/`, ordenadas por `index.json`; el número es dentro
  del barrio. Herramientas de diseño en `tools/design/`.
