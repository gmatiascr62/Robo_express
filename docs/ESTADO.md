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

## Fase 3 — Progresión: ✅ implementada

| Requisito | Estado |
|---|---|
| Menú principal: JUGAR, BARRIOS, TIENDA, AJUSTES, dinero, estrellas y próxima misión | ✅ |
| Barrios con desbloqueo por estrellas (Tranquilo 0, Residencial 18, Exclusivo 50) | ✅ Residencial y Exclusivo todavía sin misiones (Fase 5) |
| Ficha de misión (descripción, tiempo, objetivos y estrellas ganadas) | ✅ |
| Estrellas y premios únicos por estrella nueva | ✅ (ya estaba la lógica; ahora se ve en barrios y resultados) |
| Tienda: Mochila, Zapatillas y Guantes con los precios del documento, niveles totales | ✅ |
| Ajustes: volumen de música y de efectos (se guardan), borrar progreso con confirmación | ✅ |
| Resultados: REPETIR, TIENDA y SIGUIENTE/MENÚ | ✅ |
| Misiones 1 a 5 del Barrio Tranquilo | ✅ |

### Misiones

| # | Título | Tiempo | Principal | Secundarios | Introduce |
|---|---|---|---|---|---|
| 1 | La siesta de Don Roberto | 60 s | Reloj de oro | $500 · que no te descubran | Movimiento, robo, escape |
| 2 | La casa de Marta | 90 s | Collar | $800 · usar un escondite sin ser visto | Escondites |
| 3 | Cuidado con Firulais | 90 s | Notebook | $1.000 · que el perro no ladre | Perro dormilón |
| 4 | Sonríe a la cámara | 120 s | Consola | $1.200 · no activar la alarma | Cámaras y alarma |
| 5 | El gran golpe | 150 s | Joya especial | $2.000 · que el perro no te alcance | Casa grande, perro perseguidor, 1 evento aleatorio |

Cada misión muestra consejos propios hasta que se cumple su objetivo principal por primera vez.

### Verificado (Fase 3)

- 1371 comprobaciones automáticas pasan. Nuevas: compra de mejoras (precios, tope, sin plata), desbloqueo de barrios, orden y desbloqueo de misiones, mejoras aplicadas dentro de la misión, compra desde la pantalla de tienda, volúmenes guardados, pantalla de barrios.
- Misiones 2–5 en la escena real: todos los objetos, puntos de rutina y de perros son alcanzables; el inicio no está pegado a la salida; un bot (con amenazas congeladas) roba el objetivo y escapa usando menos de la mitad del tiempo; el botín secundario entra en la mochila inicial y el objetivo principal solo no alcanza.
- Sonda de dificultad (`tests/tools/campaign_bot.tscn`): un bot que va directo al objetivo sin esquivar nada. Caminando en silencio completa las misiones 1–5; caminando normal lo atrapan en la 3 (despierta a Firulais) y a veces en la 4 y 5. Las segundas y terceras estrellas exigen usar la mecánica de cada misión.
- Capturas revisadas: menú con progreso, barrios, ficha de misión, tienda, ajustes e inicio de las misiones 2–5.

### No verificado (Fase 3)

- Balance real jugando: precios, botín por misión y dificultad de cada casa son iniciales.
- Sliders de volumen y desplazamiento en pantallas chicas de celular.

## Decisiones de diseño (Fase 3)

- **Misión 5, segundo secundario:** el documento dice "completar la misión sin ser capturado", pero para escapar ya hay que no ser capturado (sería redundante). Se reemplazó por **"que el perro no te alcance"** (que el perro perseguidor no te inmovilice), que mide lo mismo que la misión introduce.
- Dos dueños nuevos: **Doña Rosa** (misión 3, lenta y algo sorda) y **Señora Elena** (misión 5, revisa escondites).
- **Borrar progreso** conserva los volúmenes de audio.
- JUGAR del menú principal entra directo a la próxima misión; la ficha con objetivos está en BARRIOS.
- Al cambiar de misión el mapa de navegación del mundo se reutiliza: ahora la misión espera a que la casa nueva esté sincronizada (antes podía arrancar con la casa anterior; lo detectaron las pruebas nuevas).

## Fase 4 — Monetización: ✅ implementada (anuncios de prueba)

Detalle técnico en `docs/ANUNCIOS.md`.

| Requisito | Estado |
|---|---|
| Juego gratis, `AdManager` desacoplado de la UI | ✅ proveedores intercambiables: AdMob, simulado, desactivado |
| AdMob con plugin compatible con Godot 4.4 | ✅ Poing Studios v4.1.0 (MIT), descargado y verificado en CI; no está en el repositorio |
| Bonificados solo en resultados y tienda; $250/$500/$800 por barrio | ✅ |
| Máximo 3 bonificados por día, guardado local | ✅ |
| Recompensa solo con confirmación del SDK; nunca doble | ✅ probado con el proveedor simulado |
| Sin anuncio disponible → el juego sigue; nada durante la misión | ✅ |
| Intersticiales solo al salir de resultados; nunca en misión, pausa, inicio, tras bonificado ni tutorial | ✅ |
| Sin intersticiales en las 3 primeras misiones; 1 cada 3; 5 min; 4 por sesión; sin banners | ✅ |
| Navegación nunca bloqueada por un intersticial | ✅ |
| Compra "quitar anuncios" (Play Billing) | 🟡 solo interfaz y campo de guardado, **sin implementar ni simular** |
| Consentimiento UMP (incluye rechazo) y cambio desde Ajustes | ✅ código; 🟡 no probado en dispositivo |
| Política de privacidad, seguridad de datos, público objetivo, lista de datos del SDK | 🟡 borradores en `docs/` (requieren revisión legal) |
| Solo anuncios de prueba; modo sin SDK en PC; desactivar por configuración; registro de eventos | ✅ |
| Verificación en dispositivo real | ❌ pendiente (la hace el usuario con `robo_express-admob-apk`) |

### Verificado (Fase 4)

- 1437 comprobaciones automáticas pasan. Nuevas: reglas de bonificados e intersticiales
  (`test_ad_policy`), recompensa solo al confirmarse y una sola vez aunque la señal se repita,
  límite diario, nada durante la misión, intersticial bloqueado en las primeras misiones y luego
  permitido, navegación inmediata sin anuncio cargado, proveedor desactivado,
  `use_test_ads` fuerza los bloques de prueba de Google.
- CI compila dos APK: el normal (anuncios simulados) y el de AdMob. En el de AdMob se comprobó con
  `aapt`: `minSdk 24`, App ID de **prueba** de Google en el manifiesto y el plugin registrado.
- Capturas revisadas: oferta en tienda y resultados, anuncio simulado y recompensa.

### No verificado (Fase 4)

- Carga y muestra de anuncios de prueba reales de Google, y el formulario UMP, en un teléfono.
- Comportamiento sin conexión con el SDK real (debería ocultar el botón y seguir).

## Decisiones de diseño (Fase 4)

- **Dos APK de prueba:** el normal no incluye el SDK (más liviano, sin red) y muestra anuncios
  **simulados** marcados como tales; el de AdMob trae el SDK real con anuncios de prueba.
- Los IDs del repositorio son los **públicos de prueba de Google**. Con `use_test_ads: true`
  el código ignora cualquier otro bloque configurado. Los reales irán como secrets de CI (Fase 5).
- **Tutorial** = misión 1 completada; además las 3 primeras misiones terminadas están libres de
  intersticiales, así que el primero puede aparecer al terminar la 4.ª.
- No se aceptan intersticiales en los primeros 60 s de la sesión ni 5 min después de un bonificado.
- La tienda ofrece la recompensa del barrio de la próxima misión.
- Si el consentimiento es requerido y no se pudo obtener, no se piden anuncios.
- El plugin no tiene la API de "opciones de privacidad" de UMP: el botón de Ajustes vuelve a
  mostrar el formulario de consentimiento.
- Guardado v2: agrega `ads.missions_since_interstitial` (migración automática desde v1).

## Pendiente

- **Fase 4 (resto):** probar en dispositivo; compra "quitar anuncios" con Play Billing; revisión legal de la política.
- **Fase 5:** misiones 6–50 (Barrio Tranquilo 6–10, Residencial y Exclusivo), arte y audio finales, exportación Android/AAB, firma, CI de compilación, documentación para Google Play, IDs reales de AdMob como secrets, enlace a la política de privacidad y créditos en el juego.

## Limitaciones conocidas

- Arte y sonido provisorios generados por código.
- Cinco misiones de campaña (más la casa de pruebas en depuración); "CONTINUAR" vuelve al menú.
- El zoom de la cámara es fijo por casa (todavía no se adapta por habitación).
