# Herramientas de diseño de misiones

- `missions_6_10.py <carpeta>`: genera `m06.json`…`m10.json` (casas, muebles, rutinas y objetivos).
  Los JSON generados son la fuente que usa el juego; el script queda como registro del diseño.
- `preview_mission.py data/missions m06 m07`: dibuja la casa en texto con muebles (`H` = escondite),
  objetos (`*`), puntos de dueños (`O`), perros (`d`), cámaras (`C`) y puertas (`+`), y avisa si un
  mueble tapa una puerta o un punto cae dentro de una pared o mueble.

La validación real son las pruebas (`tests/integration/test_phase3.gd`: todo alcanzable y un bot
termina cada misión) y la sonda de dificultad `tests/tools/campaign_bot.tscn`
(`BOT_MISSIONS=m07 BOT_WAIT=8,16 BOT_WHERE=1`).
