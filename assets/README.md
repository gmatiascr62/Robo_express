# Recursos gráficos y de audio

En la Fase 1 todo el arte y el sonido son **provisorios y generados por código**
(no hay archivos de terceros, así que no hay problemas de licencia):

- Personajes: `scripts/player/character_visual.gd` (dibujo vectorial con `_draw`).
- Pisos y paredes: `scripts/houses/tileset_factory.gd` (atlas generado en memoria).
- Muebles: `scripts/objects/furniture.gd`. Objetos: `scripts/objects/item_icon.gd`.
- Sonidos: `autoload/sfx.gd` (sintetizados al iniciar).

Arte y audio finales (Fase 5) irán en:

- `assets/characters/` — hojas de sprites del ladrón, propietarios y perros.
- `assets/environment/` — atlas de tiles y muebles.
- `assets/audio/` — música (sigilo, sospecha, persecución) y efectos.

Cada archivo agregado debe tener licencia compatible con uso comercial; registrá
autor, licencia y enlace en `assets/CREDITS.md`.
