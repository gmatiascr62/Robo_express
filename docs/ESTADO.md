# Estado del proyecto

## Fase 1 — Prototipo jugable: ✅ implementada

| Requisito | Estado |
|---|---|
| Proyecto Godot 4.4, horizontal, 1280×720 escalable | ✅ |
| Casa modular (TileMapLayer + muebles + navegación horneada) | ✅ Misión 1 |
| Ladrón con joystick analógico (silencio / caminar) y correr | ✅ |
| Colisiones con paredes y muebles | ✅ |
| Un propietario con rutina, sospecha, investigación, persecución, búsqueda y captura | ✅ Don Roberto |
| Objetos robables con progreso y cancelación | ✅ |
| Mochila con capacidad, descartar objetos y confirmación para el objetivo principal | ✅ |
| Temporizador con aviso a los 10 s | ✅ |
| Objetivo principal y dos secundarios | ✅ |
| Escape (con confirmación si falta el objetivo principal) | ✅ |
| Pantalla de resultados (botín, estrellas, premios, tiempo, objetivos) | ✅ |
| Guardado local versionado y seguro | ✅ |
| Resistencia (adelantada de la Fase 2) | ✅ |
| Ícono y pantalla de presentación (boot splash + escena de 1,5 s) | ✅ |
| Menú principal mínimo | ✅ (barrios, tienda y ajustes deshabilitados) |

### Verificado

- 135 comprobaciones automáticas pasan (unitarias + integración con la escena real).
- Capturas de pantalla revisadas: menú, inicio, robo, persecución, mochila y resultados.

### No verificado todavía

- **No se probó en un dispositivo Android real** (multitáctil, rendimiento, tamaños de pantalla, botón atrás). No hay preset de exportación todavía.
- No se probó jugando a mano con mouse/teclado; las pruebas mandan entradas por código.
- El balance (velocidades, tiempos de detección) es inicial: hay que ajustarlo jugando.

## Fase 2 — Sigilo ampliado: ✅ implementada

| Requisito | Estado |
|---|---|
| Escondites (cama, ropero, armario…) con botón OCULTAR/SALIR | ✅ Si el dueño te vio entrar, revisa el escondite y te atrapa; si no, estás a salvo |
| Dueños que revisan escondites por su cuenta | ✅ Marta (45 % de probabilidad al buscar) |
| Resistencia (correr la gasta; escondido se recupera más rápido) | ✅ |
| Puertas automáticas (se abren al pasar, se cierran solas, bloquean la visión cerradas, hacen ruido) | ✅ |
| Perros: dormilón, ladrador y perseguidor | ✅ El ladrido alerta a los dueños cercanos; el perseguidor te inmoviliza 1,6 s |
| Cámaras fijas y de barrido con detección progresiva | ✅ Cono amarillo → rojo, no ven a través de paredes |
| Alarma (10 s, sirena, luces, enfriamiento 12 s) | ✅ Los dueños van a investigar donde saltó |
| Música dinámica en tres capas sincronizadas (sigilo / sospecha / persecución) | ✅ Música original generada por `tools/generate_music.py` |
| Eventos aleatorios: corte de luz, teléfono, visita, despertador, dueño cambia de habitación | ✅ Máx. 2 por misión, ≥ 20 s entre sí, nunca en los primeros 10 s ni en los últimos 15 s |
| Pasos audibles (más frecuentes al correr) | ✅ |
| Nuevos objetivos secundarios: no activar la alarma, esconderse sin ser visto, que el perro no ladre | ✅ |
| Casa de pruebas (solo en builds de depuración) con todo lo anterior | ✅ `dev_playground`, no toca el guardado |

### Verificado (Fase 2)

- 993 comprobaciones automáticas pasan, incluidas pruebas de integración en la escena real para: esconderse sin ser visto, ser visto escondiéndose (revisión → captura), puertas, cámara → alarma → investigación → enfriamiento, decaimiento de la detección, cámara contra pared, perro dormilón (caminar en silencio vs correr), perro perseguidor que inmoviliza, corte de luz, teléfono y reglas del director de eventos.
- Prueba de resistencia (`tests/tools/soak.tscn`) con 5 semillas: un bot que deambula es atrapado en 17–30 s; un bot escondido llega a los 150 s sin errores de script; los eventos respetan las separaciones.
- Capturas revisadas: escondido, cámara detectando, alarma, perro ladrando, corte de luz.

### No verificado (Fase 2)

- **No escuché la música ni los efectos** (no tengo salida de audio): solo comprobé que se generan y se reproducen sin errores. Puede que haya que ajustar volúmenes o mezcla.
- Igual que en la Fase 1: sin dispositivo Android real ni partida manual. El balance de perros, cámaras y eventos es inicial.

## Decisiones de diseño (Fase 2)

- Las **puertas no son sólidas**: se abren solas al acercarse cualquier personaje; cerradas solo bloquean la visión. Evita trabas de navegación en móvil.
- Ser **inmovilizado por el perro no es una captura**: te frena 1,6 s y avisa a los dueños.
- A la **misión 1** se le agregaron puertas y dos escondites (cama y ropero), sin perros ni cámaras para que siga siendo introductoria.
- La **casa de pruebas** solo aparece en el menú en builds de depuración y su resultado se aplica sobre una copia del guardado.

## Pendiente

- **Fase 3:** menú completo, barrios, tienda y mejoras (la lógica de niveles ya existe en `Progression`), misiones 2–5.
- **Fase 4:** `AdManager` desacoplado, AdMob (solo anuncios de prueba), UMP, límites de intersticiales (el guardado ya reserva los campos).
- **Fase 5:** 50 misiones, arte y audio finales, exportación Android/AAB, firma, CI de compilación, documentación para Google Play.

## Limitaciones conocidas

- Arte y sonido provisorios generados por código.
- Una sola misión de campaña jugable (más la casa de pruebas en depuración); "CONTINUAR" vuelve al menú.
- El zoom de la cámara es fijo por casa (todavía no se adapta por habitación).
