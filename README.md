# Robo Express

Juego 2D top-down de sigilo y humor para Android, hecho en **Godot 4.4** con GDScript.
Controlás a un ladrón de dibujos animados que entra en casas, roba objetos, evita a los dueños y escapa antes de que se acabe el tiempo.

> Estado: **Fase 1 (prototipo jugable)**. Ver [`docs/ESTADO.md`](docs/ESTADO.md).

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
| Escapar | Botón **ESCAPAR** (aparece en la puerta) | E o Espacio |
| Mochila | Botón **MOCHILA** | I o Tab |
| Pausa | Botón **II** | Esc o P |

En PC el mouse simula el toque, así que también podés probar el joystick y los botones táctiles.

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

## Estructura

```
autoload/      Servicios globales: datos, guardado, progreso, sonido, teclas
data/          Balance, objetos, personajes, barrios y misiones (JSON editables)
scenes/        Escenas: player, characters, objects, mission, ui
scripts/       Lógica: player, ai, inventory, missions, houses, objects, save, ui, core
tests/         Pruebas unitarias, de integración y herramienta de capturas
docs/          Arquitectura, estado del proyecto y pruebas manuales
```

Más detalles en [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md).
