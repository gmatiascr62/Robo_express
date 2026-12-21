# Recursos gráficos y de audio

En la Fase 1 todo el arte y el sonido son **provisorios y generados por código**
(no hay archivos de terceros, así que no hay problemas de licencia):

- Personajes: `scripts/player/character_visual.gd` (dibujo vectorial con `_draw`; peinados y accesorios
  de cada dueño en `look` de `data/characters.json`).
- Pisos y paredes: `scripts/houses/tileset_factory.gd` (atlas generado en memoria).
- Muebles: `scripts/objects/furniture.gd`. Objetos: `scripts/objects/item_icon.gd`; el brillo del
  botín (dorado = principal, celeste = común) está en `scripts/objects/stealable.gd`.
- Sombras y contornos de paredes: `scripts/houses/wall_shade.gd` (Fase 5).
- Sonidos (Fase 5): `assets/audio/sfx/*.ogg`, compuestos por código con `tools/generate_sfx.py`
  (`python3 tools/generate_sfx.py`, necesita numpy y ffmpeg). `autoload/sfx.gd` los carga y elige variantes.
- Perros, cámaras y luces de alarma: `scripts/ai/dog_visual.gd`, `scripts/security/*.gd`.
- Música (Fase 2): `assets/audio/music_{stealth,suspicion,chase}.ogg`, tres capas de 16 s
  (120 bpm, re menor) compuestas por código en `tools/generate_music.py`. Son originales;
  se pueden regenerar o reemplazar por música final con las mismas duraciones.

Arte y audio finales (Fase 5) irán en:

- `assets/characters/` — hojas de sprites del ladrón, propietarios y perros.
- `assets/environment/` — atlas de tiles y muebles.
- `assets/audio/` — música (sigilo, sospecha, persecución) y efectos.

Cada archivo agregado debe tener licencia compatible con uso comercial; registrá
autor, licencia y enlace en `assets/CREDITS.md`.

## Marca (`assets/branding/`)

Arte provisto por el dueño del proyecto.

| Archivo | Uso |
|---|---|
| `icon_512.png` | Ícono del proyecto (`application/config/icon`) |
| `icon_1024.png`, `icon_192.png` | Ícono en alta resolución / launcher Android (`main_192x192`) |
| `adaptive_foreground_432.png`, `adaptive_background_432.png` | Ícono adaptable de Android |
| `splash.png` | Pantalla de carga (`boot_splash`) y escena `scenes/ui/splash_screen.tscn` |

Las esquinas blancas del ícono original se volvieron transparentes. Al crear el preset de exportación Android (Fase 5), asignar estos archivos en **Launcher Icons**.
