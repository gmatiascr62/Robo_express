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

## Pendiente

- **Fase 2:** escondites, puertas automáticas, perros, cámaras, alarmas, música dinámica, eventos aleatorios, pasos.
- **Fase 3:** menú completo, barrios, tienda y mejoras (la lógica de niveles ya existe en `Progression`), misiones 2–5.
- **Fase 4:** `AdManager` desacoplado, AdMob (solo anuncios de prueba), UMP, límites de intersticiales (el guardado ya reserva los campos).
- **Fase 5:** 50 misiones, arte y audio finales, exportación Android/AAB, firma, CI de compilación, documentación para Google Play.

## Limitaciones conocidas

- Arte y sonido provisorios generados por código.
- Una sola misión jugable; "CONTINUAR" vuelve al menú.
- El zoom de la cámara es fijo por casa (todavía no se adapta por habitación).
