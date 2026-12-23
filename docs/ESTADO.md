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
| Casa de pruebas con todo lo anterior | ✅ `dev_playground`, solo para tests automáticos (el botón del menú ahora es TUTORIAL) |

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
| Barrios con desbloqueo por estrellas (Tranquilo 0, Residencial 18, Exclusivo 50) | ✅ (misiones de Residencial y Exclusivo agregadas en la Fase 5) |
| Ficha de misión (descripción, tiempo, objetivos y estrellas ganadas) | ✅ |
| Estrellas y premios únicos por estrella nueva | ✅ (ya estaba la lógica; ahora se ve en barrios y resultados) |
| Tienda: Mochila, Zapatillas y Guantes, niveles totales | ✅ (precios al doble del documento desde la 0.9, pedido tras jugar) |
| Ajustes: volumen de música y de efectos (se guardan), borrar progreso con confirmación | ✅ |
| Resultados: REPETIR, TIENDA y SIGUIENTE/MENÚ | ✅ |
| Misiones 1 a 5 del Barrio Tranquilo | ✅ |

### Misiones

| # | Título | Tiempo | Principal | Secundarios | Introduce |
|---|---|---|---|---|---|
| 1 | La siesta de Don Roberto | 60 s | Reloj de oro | $500 · que no te descubran | Movimiento, robo, escape |
| 2 | La casa de Marta | 60 s | Collar | $800 · usar un escondite sin ser visto | Escondites |
| 3 | Cuidado con Firulais | 60 s | Notebook | $1.000 · que el perro no ladre | Perro dormilón |
| 4 | Sonríe a la cámara | 80 s | Consola | $1.200 · no activar la alarma | Cámaras y alarma |
| 5 | El gran golpe | 100 s | Joya especial | $2.000 · que el perro no te alcance | Casa grande, perro perseguidor, 1 evento aleatorio |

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
| Compra "quitar anuncios" (Play Billing) | 🟡 implementada en la versión 13 (0.11.0) con godot-google-play-billing 3.3.0; falta probar una compra real con una cuenta de tester de licencias |
| Consentimiento UMP (incluye rechazo) y cambio desde Ajustes | ✅ código; 🟡 no probado en dispositivo |
| Política de privacidad, seguridad de datos, público objetivo, lista de datos del SDK | 🟡 borradores en `docs/` (requieren revisión legal) |
| Solo anuncios de prueba; modo sin SDK en PC; desactivar por configuración; registro de eventos | ✅ |
| Verificación en dispositivo real | ✅ el usuario informó que los anuncios funcionan en su teléfono |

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

- Formulario UMP en una región que lo exige (Europa): no se probó en un teléfono.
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

## Fase 5 — Contenido y publicación: 🟡 en curso

| Requisito | Estado |
|---|---|
| 50 misiones | ✅ 50 de 50: Barrio Tranquilo (10), Barrio Residencial (15) y Barrio Exclusivo (25) |
| Ajustar dificultad y economía | ✅ primer ajuste jugando (era muy fácil): tiempos −35% (`tools/design/set_time_limits.py` con `tests/tools/measure_times.tscn`), mejoras ×2 de precio, dueños ven 20% más lejos y descubren 30% más rápido (`balance.json` → `owners`). Bot: las 50 misiones tienen al menos una forma de escapar y ningún intento se quedó sin tiempo |
| Gráficos y sonidos finales | ✅ arte y sonido propios generados por código (sin archivos de terceros); falta escucharlos y verlos en un teléfono |
| Optimizar rendimiento | ✅ contador de FPS en Ajustes; en el teléfono del dueño da 120 FPS (mín 120) hasta la mitad de la campaña; falta medir las mansiones del Exclusivo |
| Idioma inglés | ✅ automático: español si el teléfono está en español, inglés en cualquier otro idioma; se puede forzar en Ajustes (IDIOMA). Traducidos los 417 textos: menús, HUD, tutorial, 50 misiones, objetos y créditos. En 0.10.1 se corrigió la mezcla de idiomas en teléfonos en español (Godot traducía solo los botones usando inglés de respaldo). Falta que lo revise alguien con inglés nativo |
| Tutorial guiado | ✅ casa `tutorial` con 8 pasos (flecha + texto), se abre sola la primera vez y desde el menú; no da dinero ni estrellas |
| Escape automático | ✅ al llegar a la puerta con el objetivo principal se escapa solo; sin él aparece ESCAPAR para irse igual (cambio pedido sobre el punto 17 del documento, que pedía pulsar ESCAPAR siempre) |
| Exportación Android y AAB | ✅ preset "Android Release" (Gradle, `targetSdk` 36, `minSdk` 24, arm64 + armv7) |
| GitHub Actions | ✅ pruebas + APK simulado + APK con AdMob + AAB firmado (secrets) |
| Requisitos de Google Play | 🟡 guía en `docs/PUBLICACION.md`; créditos y licencias en el juego; botón de política de privacidad cuando haya URL |
| Materiales de publicación | ✅ `store/`: icono 512, gráfico 1024×500, 8 capturas 1920×1080 con el arte nuevo; textos en `docs/FICHA_TIENDA.md` |

### Misiones 6–10

| # | Título | Tiempo | Principal | Secundarios | Introduce |
|---|---|---|---|---|---|
| 6 | El ladrido de Pocho | 65 s | Joyero | $1.300 · que el perro no ladre | Perro ladrador; dueño con auriculares |
| 7 | Doble turno | 80 s | Televisor (4 espacios) | $1.800 · que no te descubran | Dos dueños a la vez |
| 8 | Siesta vigilada | 80 s | Diamante | sin alarma · que el perro no ladre | Siesta + perro dormilón + cámaras |
| 9 | La vecina chusma | 85 s | Cuadro (3 espacios) | $2.200 · usar un escondite sin ser visto | Dueña que revisa escondites + 2 eventos |
| 10 | El vecino del año | 120 s | Trofeo | $3.500 · que no te descubran | Final: perro perseguidor, cámaras, alarma, evento |

Objetos nuevos: cuadro, guitarra, cámara de fotos, alcancía y trofeo. Dueños nuevos: Nico,
Javier, Lucía, Don Tito, Beatriz y Don Ramiro.

### Barrio Residencial (misiones 11–25)

Se desbloquea con 18 estrellas y paga $500 por estrella nueva. Las casas se arman con un kit de
habitaciones (`tools/design/house_kit.py` + `tools/design/residencial.py`): paredes, puertas y muebles
se ubican solos sin tapar puertas, y el script comprueba que todo sea alcanzable antes de escribir el JSON.

| # | Título | Tiempo | Principal | Secundarios | Dueños, perros y extras |
|---|---|---|---|---|---|
| 1 | Bienvenido al Residencial | 85 s | Lingote de oro | $2.500 · que no te descubran | Chela; Copito (ladrador) |
| 2 | La mudanza | 85 s | Escultura | $3.000 · escondite sin ser visto | Lucía, Javier; 1 evento(s) |
| 3 | Noche de póker | 95 s | Diamante | $3.200 · que no te descubran | Tano, Chela, Mauro |
| 4 | Dos perros, un problema | 85 s | Jarrón | que el perro no ladre · $2.800 | Carlos; Siesta (dormilón), Bocha (ladrador) |
| 5 | Sonría, lo estamos filmando | 95 s | Joya especial | sin alarma · $3.500 | Señora Elena; 4 cámaras |
| 6 | Apagón | 85 s | Cuadro | que no te descubran · $3.000 | Javier, Nico; 2 evento(s) |
| 7 | La abuela insomne | 85 s | Joyero | que el perro no ladre · que no te descubran | Abuela Nilda; Pelusa (dormilón) |
| 8 | Guardianes | 95 s | Lingote de oro | que el perro no te alcance · $3.500 | Beatriz; Trueno (perseguidor), Chispa (ladrador) |
| 9 | El coleccionista | 100 s | Escultura | sin alarma · escondite sin ser visto | Carlos; 2 cámaras |
| 10 | Fiesta sorpresa | 100 s | Consola | $3.500 · que no te descubran | Lucía, Tano, Chela; 2 evento(s) |
| 11 | El deportista | 95 s | Trofeo | que el perro no te alcance · $3.000 | Mauro; Rayo (perseguidor) |
| 12 | El vigilador | 100 s | Diamante | sin alarma · que no te descubran | Vigilador; 2 cámaras |
| 13 | La veterinaria | 100 s | Lingote de oro | que el perro no ladre · que el perro no te alcance | Dra. Paz; Lola (dormilón), Toto (ladrador), Rex (perseguidor) |
| 14 | Alarma doble | 100 s | Cuadro | sin alarma · $4.000 | Tano, Chela; Huracán (perseguidor); 3 cámaras, 1 evento(s) |
| 15 | La casa del intendente | 120 s | Escultura | $4.500 · que no te descubran | El Intendente, Vigilador; Bruno (ladrador), Tango (perseguidor); 3 cámaras, 2 evento(s) |

Objetos nuevos: escultura, lingote de oro, jarrón y perfume. Dueños nuevos: Abuela Nilda, Mauro,
Tano, Chela, Vigilador, Dra. Paz y El Intendente. BARRIOS ahora se desplaza cuando hay más de dos filas.

**Sonda de dificultad (Residencial):** cada misión tiene al menos una forma en que el bot ingenuo escapa
(directo, caminando o esperando al inicio) y otras en que lo atrapan; el bot nunca se esconde, así que
para una persona deberían ser más fáciles. Las más duras para el bot: 21 (El deportista) y 24 (Alarma
doble), donde solo escapa a veces. Se corrigió la 18: el perro perseguidor tapaba el único camino.

### Barrio Exclusivo (misiones 26–50)

Se desbloquea con 50 estrellas, paga $1.000 por estrella nueva y el anuncio bonificado da $800. Las
mansiones son más grandes (habitaciones de 6 filas, hasta 63 baldosas de ancho) y se generan con
`tools/design/exclusivo.py`, que usa el mismo kit que el Residencial (`mission_kit.py`).

| # | Título | Tiempo | Principal | Secundarios | Dueños, perros y extras |
|---|---|---|---|---|---|
| 1 | Bienvenido al Exclusivo | 100 s | Corona | $5.000 · que no te descubran | Don Alfonso; Duque (ladrador); 2 cámaras |
| 2 | La diva | 100 s | Disco de oro | $5.000 · que no te descubran | Valentina, Chef Gastón |
| 3 | El mayordomo | 105 s | Huevo enjoyado | escondite sin ser visto · $5.500 | Don Alfonso, Mayordomo Ernesto |
| 4 | Cocina de autor | 100 s | Violín antiguo | que el perro no ladre · $5.000 | Chef Gastón; Pimienta (ladrador) |
| 5 | El guardaespaldas | 105 s | Corona | que no te descubran · $5.500 | Valentina, Gorila (guardaespaldas) |
| 6 | La condesa | 100 s | Estampilla rara | sin alarma · que el perro no ladre | Condesa Victoria; Bizcocho (dormilón); 2 cámaras |
| 7 | Noche de gala | 115 s | Diamante | $6.000 · que no te descubran | Don Alfonso, Valentina, Condesa Victoria, Chef Gastón; 2 evento(s) |
| 8 | Museo privado | 115 s | Huevo enjoyado | sin alarma · escondite sin ser visto | Mayordomo Ernesto; 4 cámaras |
| 9 | Perros de raza | 105 s | Violín antiguo | que el perro no te alcance · $5.500 | Condesa Victoria; Duquesa (perseguidor), Barón (perseguidor), Coco (ladrador) |
| 10 | El inventor | 100 s | Lingote de oro | sin alarma · $5.000 | Profesor Bernardo; 3 cámaras; 2 evento(s) |
| 11 | Corte total | 105 s | Corona | que no te descubran · $6.000 | Don Alfonso, Valentina; 2 cámaras; 3 evento(s) |
| 12 | Fiesta en la mansión | 115 s | Huevo enjoyado | $6.500 · que el perro no te alcance | Valentina, Chef Gastón, Don Alfonso; Tornado II (perseguidor); 2 evento(s) |
| 13 | Sala de trofeos | 100 s | Disco de oro | sin alarma · $5.500 | Gorila (guardaespaldas); 2 cámaras |
| 14 | Doble vigilancia | 115 s | Diamante | que no te descubran · $6.000 | Mayordomo Ernesto, Gorila (guardaespaldas) |
| 15 | La herencia | 100 s | Corona | que el perro no ladre · que no te descubran | Condesa Victoria; Nube (dormilón), Algodón (dormilón) |
| 16 | Concierto privado | 105 s | Violín antiguo | sin alarma · $5.500 | Valentina, Chef Gastón; 3 cámaras; 1 evento(s) |
| 17 | El estudio del magnate | 115 s | Estampilla rara | sin alarma · que no te descubran | Don Alfonso, Mayordomo Ernesto; Rufo (ladrador); 3 cámaras |
| 18 | Tres perros, tres cámaras | 115 s | Huevo enjoyado | sin alarma · que el perro no te alcance | Profesor Bernardo; Tuerca (dormilón), Tornillo (ladrador), Turbo (perseguidor); 3 cámaras |
| 19 | La bóveda | 115 s | Corona | sin alarma · $6.500 | Don Alfonso, Valentina; Sombra (perseguidor); 4 cámaras |
| 20 | Cena con el chef | 115 s | Diamante | que el perro no ladre · $6.500 | Chef Gastón, Don Alfonso, Condesa Victoria; Canela (ladrador); 2 evento(s) |
| 21 | Todos alerta | 115 s | Violín antiguo | que el perro no te alcance · $5.500 | Mayordomo Ernesto, Gorila (guardaespaldas); Rayo II (perseguidor), Centella (perseguidor) |
| 22 | La colección completa | 120 s | Escultura | sin alarma · escondite sin ser visto | Condesa Victoria, Mayordomo Ernesto; 4 cámaras |
| 23 | Tormenta | 115 s | Huevo enjoyado | que no te descubran · que el perro no ladre | Don Alfonso, Valentina, Chef Gastón; Moro (dormilón), Trueno II (ladrador); 3 evento(s) |
| 24 | El ensayo general | 120 s | Corona | sin alarma · $7.000 | Valentina, Don Alfonso, Gorila (guardaespaldas); Fiera (perseguidor); 3 cámaras |
| 25 | El último golpe | 120 s | Corona | $8.000 · que no te descubran | Don Alfonso, Mayordomo Ernesto, Gorila (guardaespaldas); Fantasma (dormilón), Trueno III (ladrador), Rey (perseguidor); 4 cámaras; 2 evento(s) |

Objetos nuevos: corona, huevo enjoyado, estampilla rara, violín antiguo y disco de oro. Dueños nuevos:
Don Alfonso, Valentina (casi no oye mientras canta), Mayordomo Ernesto (oye muy bien y revisa
escondites), Chef Gastón, Gorila (guardaespaldas rápido), Condesa Victoria (sueño liviano, revisa
escondites) y Profesor Bernardo.

**Sonda de dificultad (Exclusivo):** en las 25 misiones el bot ingenuo escapa en
alguna de sus 24 corridas (directo en silencio, caminando, o esperando 12 s o 24 s al inicio). Las más
duras para el bot son la 5 (El guardaespaldas), 11 (Corte total) y 12 (Fiesta en la mansión), donde
escapa 1 vez de 24; la más fácil es la 15 (La herencia), 22 de 24. Se corrigieron la 1, 17, 19, 20, 23
y 24, donde el bot nunca escapaba (un dueño arrancaba al lado del objetivo, un perro perseguidor tapaba el
pasillo o una cámara miraba directo al objeto). El bot ahora informa qué dueño lo atrapó.

### Pasada de arte

Todo sigue dibujado por código (sin archivos de terceros), pero con el estilo del documento:
contornos negros marcados y colores vivos.

- **Botín:** cada objeto robable flota dentro de una "calcomanía" blanca con borde de color, un anillo
  que late en el piso y destellos que giran. **Dorado** = objetivo principal (con estrella);
  **celeste** = botín común. Así no se confunde con los muebles de la casa.
- **Muebles:** formas redondeadas con borde grueso, brillo arriba y sombra. Más detalle: almohadas y
  sábana en las camas, cajones con manijas, bacha y hornallas en la mesada, platos en la mesa, plantas
  con hojas, pantalla con reflejo, espuma en la bañera.
- **Pisos y paredes:** tablas de madera con vetas y tonos alternados, cerámica con brillo, alfombra
  con motivo, azulejos con brillo, felpudo de salida rayado, paredes con ladrillos. Las paredes
  proyectan sombra sobre el piso y tienen contorno negro donde tocan el piso (`scripts/houses/wall_shade.gd`).
- **Personajes:** cabeza más grande y expresiva (cejas y boca según el ánimo: tranquilo, sospecha
  cuando mira, enojo cuando persigue, susto, festejo), brazos completos, ropa sombreada, zapatos.
  Cada dueño tiene su silueta: peinados (corto, largo, rodete, rulos, parado, pelado), sombreros
  (gorro de chef, gorra, tiara), anteojos, anteojos negros, aros, saco, delantal, corbata y moño.
  El ladrón tiene gorro con pompón, antifaz y mochila.
- **Perros:** una raza por tipo, para reconocerlos de lejos: **basset** el dormilón (largo, orejas
  caídas, párpados pesados), **terrier** el ladrador (chico, orejas paradas, barba) y **dóberman** el
  perseguidor (grande, orejas en punta, collar con pinches). Ladran con la boca abierta y sacan la
  lengua al correr. Hoja de personajes: `SHOT_ONLY=characters` en `tests/tools/screenshots.tscn`.

### Sonidos

33 efectos nuevos sintetizados con `tools/generate_sfx.py` (osciladores, ruido filtrado, campanas y
un poco de reverb; sin grabaciones de terceros) y guardados como OGG en `assets/audio/sfx/` (380 KB).

- Pasos, robo y ladridos tienen 3 variantes cada uno y se reproducen con un leve cambio de tono.
- Cada raza ladra distinto: el terrier chilla, el dóberman retumba y el basset hace un "guau" lento.
- Robo: campanitas que suben. Alerta "!": golpe de metales. Sospecha: silbido curioso.
- Atrapado: silbato que baja y "boing". Perder: trombón triste. Ganar: fanfarria de campanas.
- Eventos: teléfono antiguo, timbre "din-don", despertador de campanas, corte de luz con zumbido que se
  apaga; alarma con sirena, cámara con chirrido de servo, puerta que cruje, ropa al esconderse.
- Comprobado con espectrogramas (sin cortes ni clics); no se pudo escuchar desde aquí.

### Verificado (Fase 5)

- 5669 comprobaciones automáticas pasan (con las 50 misiones; antes 3296 con 25). Las pruebas de misiones ahora recorren **todas** las del
  índice: puntos alcanzables, inicio seguro, un bot con amenazas congeladas termina cada una en
  menos de la mitad del tiempo y el botín secundario entra en la mochila inicial.
- Sonda de dificultad (bot que va directo, sin esconderse):
  - M6 y M8: el bot en silencio escapa casi siempre; en M8 la mitad de las veces despierta al perro.
  - M7 y M9: el bot directo siempre cae; **esperando el momento** (8 s o 32 s) escapa. Exigen observar.
  - M10: el bot directo escapa; si se demora, Don Ramiro va a ver su trofeo y lo atrapa.
- CI: el AAB se compila, se verifica la firma, que no sea depurable y el manifiesto (paquete,
  versión 5, `minSdk` 24, `targetSdk` 36, App ID de prueba).
- Capturas revisadas: barrios con 10 misiones, ficha, inicio de las misiones 6–10, ajustes y créditos.

### No verificado (Fase 5)

- Jugar las misiones 6–50 en un teléfono (dificultad real, legibilidad).
- Desplazar la lista de BARRIOS con el dedo (probado solo en PC).
- El AAB instalado desde Google Play (requiere tu cuenta y la clave de subida).
- `targetSdk` 36 con la plantilla de Godot 4.4.1 en un teléfono con Android 15/16 (barras del sistema).

## Decisiones de diseño (Fase 5)

- Las casas se describen con un script de diseño (`tools/design/missions_6_10.py`) y se guardan
  como JSON fijos: la distribución no se genera al azar al jugar (como pide el documento).
- Los IDs reales de AdMob **solo** entran en un AAB lanzado a mano con `ids_reales`; los AAB de cada
  push usan los de prueba, para no generar impresiones propias por error.
- Sin secrets de firma, el CI firma con una clave temporal y lo dice en el nombre del artifact.
- `targetSdk`/`compileSdk` 36 se aplican al compilar el AAB (la plantilla trae 34; Play exige uno reciente).
- Créditos con las licencias MIT de Godot y del plugin de AdMob dentro del juego (Ajustes → CRÉDITOS).

## Pendiente

- **Fase 4 (resto):** probar en un dispositivo la compra "quitar anuncios" (versión 13); revisión legal de la política.
- **Fase 5 (resto):** arte y audio finales, medir rendimiento en un teléfono, balance jugando.
- **Para publicar (lo hace el dueño de la cuenta):** clave de subida y secrets, cuenta de Play Console, IDs reales de AdMob, política publicada en una URL (ver `docs/PUBLICACION.md`).

## Limitaciones conocidas

- Arte y sonido provisorios generados por código.
- 50 misiones de campaña (más la casa de pruebas en depuración); después de la 50 "CONTINUAR" vuelve al menú.
- El zoom de la cámara es fijo por casa (todavía no se adapta por habitación).
