# Robo Express

Juego 2D top-down de sigilo y humor para Android, hecho en **Godot 4.4** con GDScript.
Controlás a un ladrón de dibujos animados que entra en casas, roba objetos, evita a los dueños y escapa antes de que se acabe el tiempo.

> Estado: **Fase 3 (barrios, estrellas, tienda, mejoras y misiones 1–5)**. Ver [`docs/ESTADO.md`](docs/ESTADO.md).

## Abrir el proyecto

1. Instalá **Godot 4.4.x estable** (versión estándar, no hace falta la de .NET): <https://godotengine.org/download>
2. Abrí Godot → **Importar** → elegí `project.godot` de este repositorio.
3. Presioná **F5** (o ▶). Arranca con la pantalla de presentación y después el menú principal; tocá **JUGAR**.

La primera vez Godot importa el proyecto y crea la carpeta `.godot/` (está en `.gitignore`).

## Controles

| Acción | Táctil (Android) | Teclado (PC) |
|---|---|---|
| Moverse | Joystick a la izquierda (tocá en cualquier parte de la mitad izquierda) | WASD / flechas |
| Caminar en silencio | Inclinar poco el joystick | Mantener Ctrl o Alt |
| Correr | Botón **CORRER** (mantener) | Mantener Shift |
| Escapar / Ocultarse / Salir del escondite | Botón de acción (**ESCAPAR**, **OCULTAR** o **SALIR** según dónde estés) | E o Espacio |
| Mochila | Botón **MOCHILA** | I o Tab |
| Pausa | Botón **II** | Esc o P |

En PC el mouse simula el toque, así que también podés probar el joystick y los botones táctiles.

## APK de prueba

Cada push compila en GitHub Actions (workflow **Android APK**) dos APK de depuración. Se descargan
desde **Actions** → la ejecución más reciente → **Artifacts**:

| Artifact | Anuncios |
|---|---|
| `robo_express-apk` | **Simulados** (cartel "SIMULADO"), sin SDK ni red. Liviano. |
| `robo_express-admob-apk` | **SDK real de Google con anuncios de prueba** y consentimiento UMP. Pesado (~176 MB). |
| `robo_express-aab-…` | Paquete de publicación para Google Play (ver `docs/PUBLICACION.md`). No se instala directamente. |

Los dos usan el mismo nombre de paquete y se firman con una clave de depuración generada en cada
compilación: para cambiar de uno a otro, o actualizar, hay que desinstalar la versión anterior.
No sirven para Google Play.

Anuncios, consentimiento y privacidad: ver `docs/ANUNCIOS.md`, `docs/POLITICA_PRIVACIDAD.md` y
`docs/PLAY_SEGURIDAD_DATOS.md`. Publicación: `docs/PUBLICACION.md` y `docs/FICHA_TIENDA.md`. Para jugar en PC sin anuncios: `godot --path . -- --no-ads`.

## Pruebas automáticas

```bash
godot --headless --path . --import          # solo la primera vez
godot --headless --path . --fixed-fps 60 res://tests/run_tests.tscn
```

El código de salida es 0 si todo pasa. Incluye pruebas unitarias (mochila, economía, estrellas, guardado, objetivos, validación de datos) y de integración: un "bot" juega la misión 1 en la escena real, con navegación, colisiones, robo, detección, captura, tiempo agotado y escape.
GitHub Actions las corre en cada push (`.github/workflows/tests.yml`).

Capturas de referencia (necesitan un renderizador real; en Linux sin pantalla, con `xvfb-run`):

```bash
SHOT_DIR=/tmp/shots godot --path . --rendering-driver opengl3 res://tests/tools/screenshots.tscn
```

El menú tiene **TUTORIAL** (`data/missions/tutorial.json`): una casa fácil guiada paso a paso (caminar, robar, mochila, esconderse, escapar). La primera vez que un jugador nuevo toca JUGAR arranca el tutorial. No da dinero ni estrellas. La antigua casa de pruebas (`dev_playground.json`) queda solo para los tests automáticos.

Prueba de resistencia (un bot juega varias partidas con distintas semillas y reporta errores):

```bash
godot --headless --path . --fixed-fps 60 res://tests/tools/soak.tscn
```

Sonda de dificultad (un bot va directo al objetivo en cada misión y cuenta cómo terminó):

```bash
godot --headless --path . --fixed-fps 60 res://tests/tools/campaign_bot.tscn
```

La música (`assets/audio/music_*.ogg`) se genera con `python3 tools/generate_music.py` (necesita numpy y ffmpeg con libvorbis).

## Estructura

```
autoload/      Servicios globales: datos, guardado, progreso, sonido, teclas
data/          Balance, objetos, personajes, barrios y misiones (JSON editables)
scenes/        Escenas: player, characters, objects, mission, ui
scripts/       Lógica: player, ai, security, inventory, missions, houses, objects, save, ui, core
tools/         Generador de música
tests/         Pruebas unitarias, de integración y herramienta de capturas
docs/          Arquitectura, estado del proyecto y pruebas manuales
```

Más detalles en [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md).
