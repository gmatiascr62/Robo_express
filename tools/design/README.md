# Herramientas de diseño de misiones

- `missions_6_10.py <carpeta>`: genera `m06.json`…`m10.json` (casas, muebles, rutinas y objetivos).
  Los JSON generados son la fuente que usa el juego; el script queda como registro del diseño.
- `house_kit.py`: kit de casas por habitaciones (fila de arriba, pasillo, fila de abajo con la
  entrada). Ubica paredes, puertas y muebles sin tapar puertas y comprueba con un recorrido que todo
  sea alcanzable y haya al menos dos escondites.
- `mission_kit.py`: arma una misión completa a partir de una casa del kit (objetos, rutinas,
  perros, cámaras, eventos y objetivos) y comprueba que el botín pedido entre en la mochila inicial.
- `residencial.py <carpeta>`: genera `m11.json`…`m25.json` (Barrio Residencial) con el kit. Si
  alguna comprobación falla no escribe nada.
- `exclusivo.py <carpeta>`: genera `m26.json`…`m50.json` (Barrio Exclusivo, mansiones más grandes).
- `preview_mission.py data/missions m06 m07`: dibuja la casa en texto con muebles (`H` = escondite),
  objetos (`*`), puntos de dueños (`O`), perros (`d`), cámaras (`C`) y puertas (`+`), y avisa si un
  mueble tapa una puerta o un punto cae dentro de una pared o mueble.

La validación real son las pruebas (`tests/integration/test_phase3.gd`: todo alcanzable y un bot
termina cada misión) y la sonda de dificultad `tests/tools/campaign_bot.tscn`
(`BOT_MISSIONS=m07 BOT_WAIT=8,16 BOT_WHERE=1`).
