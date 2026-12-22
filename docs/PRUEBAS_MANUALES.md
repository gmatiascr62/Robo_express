# Pruebas manuales — Fases 1 a 3

Marcar cada punto en PC y en un dispositivo Android antes de cerrar la fase.

## Controles
- [ ] El joystick aparece donde se toca en la mitad izquierda y vuelve al soltar.
- [ ] Inclinación pequeña = caminar lento (animación agachada); completa = caminar.
- [ ] CORRER funciona mientras otro dedo mueve el joystick (multitáctil).
- [ ] Con la resistencia en cero deja de correr pero sigue caminando; vuelve a correr al recuperar un poco.
- [ ] Teclado: WASD/flechas, Shift, Ctrl, E, I, Esc.

## Colisiones y navegación
- [ ] El ladrón no atraviesa paredes ni muebles, ni se traba en las puertas.
- [ ] Don Roberto recorre su rutina (sillón → heladera → baño → pasillo) sin trabarse.

## Robo y mochila
- [ ] Al acercarse a un objeto aparece el anillo de progreso; al alejarse se cancela.
- [ ] Con la mochila llena aparece "¡Mochila llena!" y el objeto muestra una cruz.
- [ ] La mochila pausa el juego; durante una persecución no se abre.
- [ ] Tirar el reloj de oro pide confirmación; el objeto queda en el suelo.

## Detección
- [ ] Dormido no ve; correr cerca lo despierta; caminar en silencio no.
- [ ] Despierto: `?` → `?` amarillo → `!` rojo según cuánto te ve.
- [ ] No te ve a través de paredes (el cono se corta).
- [ ] Si lo perdés, busca en la última posición y después vuelve a su rutina.

## Fin de misión
- [ ] A los 10 s el reloj se pone rojo y suena el aviso.
- [ ] Tiempo agotado / captura: se pierde el botín, no el dinero.
- [ ] Escapar sin el reloj de oro pide confirmación y no da estrellas.
- [ ] Escapar con el objetivo: estrellas nuevas pagan $200 cada una, solo la primera vez.
- [ ] REPETIR reinicia; MENÚ/CONTINUAR vuelve al menú con dinero y estrellas actualizados.

## Guardado
- [ ] Cerrar la app y volver a abrirla conserva dinero y estrellas.
- [ ] Cerrar la app durante una misión no guarda el botín de ese intento.
- [ ] Mandar la app a segundo plano durante la misión la pausa.

## Fase 2 (usar CASA DE PRUEBAS en build de depuración)

### Escondites y puertas
- [ ] Junto a cama/ropero el botón dice OCULTAR; escondido dice SALIR y se ven los ojos.
- [ ] Esconderse sin que te vean: el dueño pasa de largo.
- [ ] Esconderse a la vista: el dueño abre el escondite y te atrapa.
- [ ] Las puertas se abren al acercarse (ladrón, dueños, perros) y se cierran solas; cerradas cortan el cono de visión.

### Perros
- [ ] Dormilón: caminando en silencio no se despierta; corriendo cerca sí y ladra.
- [ ] Ladrador: al verte ladra ("¡GUAU!") y el dueño cercano va a investigar.
- [ ] Perseguidor: te alcanza, quedás inmovilizado un momento y después podés seguir.

### Cámaras y alarma
- [ ] El cono se pone amarillo mientras te detecta y rojo al completarse.
- [ ] La alarma pone la pantalla roja intermitente, enciende las luces y suena la sirena unos 10 s.
- [ ] No se puede volver a disparar enseguida (enfriamiento).

### Música y eventos
- [ ] La música cambia suave de sigilo → sospecha → persecución y vuelve.
- [ ] Volumen de música y efectos equilibrado (no verificado: no se escuchó todavía).
- [ ] Corte de luz: la casa se oscurece, las cámaras se apagan y los dueños ven menos.
- [ ] Teléfono / timbre / despertador distraen al dueño ("...").
- [ ] Nunca hay más de 2 eventos ni uno en los primeros 10 s.

## Fase 3

### Menú y barrios
- [ ] El menú muestra dinero, estrellas y la próxima misión; JUGAR la abre.
- [ ] BARRIOS: Tranquilo abierto; Residencial y Exclusivo muestran cuántas estrellas faltan.
- [ ] Las misiones bloqueadas no se pueden abrir; la ficha muestra descripción, tiempo y objetivos.
- [ ] El botón atrás de Android vuelve al menú (o cierra la ficha).

### Tienda
- [ ] Comprar descuenta el precio y sube el nivel; sin plata el botón está apagado.
- [ ] Mochila 15/20/25/30 espacios se ve en el HUD de la misión (0/15…).
- [ ] Zapatillas: se nota más rápido; Guantes: el anillo de robo se llena más rápido.
- [ ] Al nivel 4 dice MÁXIMO.

### Ajustes
- [ ] Mover el volumen de música cambia la música en la próxima misión; en 0 % no suena.
- [ ] El volumen de efectos suena una muestra al soltar.
- [ ] Cerrar y abrir la app conserva los volúmenes.
- [ ] BORRAR PROGRESO pide confirmación y deja dinero, estrellas y mejoras en cero.

### Misiones 2–5
- [ ] M2: Marta va al dormitorio; escondiéndose sin que te vea se cumple el secundario.
- [ ] M3: pasar junto a Firulais caminando en silencio no lo despierta; caminando normal sí.
- [ ] M4: esperar a que la cámara gire para robar la consola sin alarma.
- [ ] M5: Tornado persigue en la sala de trofeos; el ropero de la sala sirve para esperar.
- [ ] Resultados: SIGUIENTE abre la misión siguiente; TIENDA abre la tienda.

## Fase 4 — Anuncios

Usar `robo_express-admob-apk` (anuncios de prueba reales de Google) salvo que se indique.
Para ver el registro: `adb logcat -s godot | grep AdManager`.

### Consentimiento
- [ ] Primer inicio: fuera de Europa normalmente no aparece formulario (es lo esperado).
- [ ] Ajustes → PRIVACIDAD DE ANUNCIOS aparece solo si hay formulario; al tocarlo se abre.
- [ ] Rechazar en el formulario: el juego sigue y los anuncios (si hay) siguen funcionando.

### Bonificados
- [ ] Resultados: aparece "VER ANUNCIO: +$250" (Barrio Tranquilo) y "quedan N hoy".
- [ ] El anuncio dice "Test Ad"; al verlo completo suma $250 y aparece el aviso.
- [ ] Cerrar el anuncio antes de tiempo **no** suma plata.
- [ ] Tras 3 vistos en el día el botón desaparece; al día siguiente vuelve.
- [ ] Tienda: mismo botón con el monto del barrio de la próxima misión.
- [ ] Nunca aparece durante la misión ni en la pausa.
- [ ] Modo avión: el botón no aparece y todo sigue funcionando.

### Intersticiales
- [ ] Instalación limpia: misiones 1, 2 y 3 sin intersticial.
- [ ] Al terminar la 4.ª misión (con más de 1 min de app abierta) puede aparecer uno al tocar REPETIR/TIENDA/SIGUIENTE/MENÚ.
- [ ] Después no vuelve a aparecer hasta 3 misiones más y 5 minutos.
- [ ] No aparece justo después de ver un bonificado (5 min).
- [ ] Al cerrar el intersticial se llega a la pantalla elegida; sin anuncio, se llega al instante.
- [ ] No hay banners en ningún lado.

### APK simulado (`robo_express-apk`)
- [ ] El anuncio simulado dice "ANUNCIO DE PRUEBA (SIMULADO)" y paga al terminar la cuenta.

## Fase 5 — Misiones 6 a 10

- [ ] BARRIOS muestra 10 misiones en el Barrio Tranquilo y se desbloquean en orden.
- [ ] M6: Pocho ladra si te ve y Nico viene; caminando cerca de Nico no te oye.
- [ ] M7: con Lucía en el sillón no se puede robar la tele sin que te vea; esperar a que vaya a la cocina.
- [ ] M8: robar el diamante sin alarma esperando que la cámara gire; Manchita no se despierta caminando despacio.
- [ ] M9: Beatriz revisa los escondites; hay 2 eventos (teléfono, timbre, etc.).
- [ ] M10: Rocky persigue en la sala de trofeos; Don Ramiro va a mirar su trofeo después de la tele.
- [ ] Después de la misión 10, CONTINUAR vuelve al menú.
- [ ] Ajustes → CRÉDITOS muestra las licencias y se puede desplazar.
- [ ] Ninguna misión es imposible ni demasiado fácil (anotar tiempos y estrellas).

## Barrio Residencial (misiones 11–25)

- [ ] Con menos de 18 estrellas el Residencial dice cuántas faltan; con 18 se abre la misión 11.
- [ ] La lista de misiones se desplaza con el dedo y abre centrada en la próxima misión.
- [ ] Premio por estrella nueva: $500; anuncio bonificado: $500.
- [ ] M13: tres jugadores en la mesa del comedor se levantan de a uno.
- [ ] M16: los cortes de luz oscurecen la casa y los dueños ven menos.
- [ ] M17: la abuela se despierta con poco ruido.
- [ ] M22: el vigilador recorre toda la casa y revisa escondites.
- [ ] M23: tres perros distintos (dormilón, ladrador, perseguidor) se distinguen a simple vista.
- [ ] Ninguna casa tiene una puerta tapada ni un objeto inalcanzable.
- [ ] Anotar las misiones que resulten imposibles o demasiado fáciles.

## Barrio Exclusivo (misiones 26–50)

- [ ] Con menos de 50 estrellas el Exclusivo dice cuántas faltan; con 50 se abre la misión 26.
- [ ] Premio por estrella nueva: $1.000; anuncio bonificado: $800.
- [ ] Las mansiones (hasta 63 baldosas de ancho) se recorren bien con la cámara y el joystick.
- [ ] M27: Valentina casi no oye mientras canta; Gastón sí.
- [ ] M28 y M39: Ernesto, el mayordomo, revisa escondites y oye muy bien.
- [ ] M30: Gorila, el guardaespaldas, corre más rápido que vos.
- [ ] M31 y M40: la condesa se despierta con poco ruido.
- [ ] M46: dos perros perseguidores; hay que usar puertas y escondites.
- [ ] M50: final con 3 dueños, 3 perros, 4 cámaras y eventos.
- [ ] Después de la misión 50, CONTINUAR vuelve al menú.
- [ ] Iconos nuevos: corona, huevo enjoyado, estampilla, violín y disco de oro se distinguen.


## Arte (pasada de la Fase 5)

- [ ] El botín se distingue de los muebles: brilla, flota y tiene destellos.
- [ ] El objetivo principal es dorado con estrella; el botín común, celeste.
- [ ] Muebles, pisos y paredes se ven nítidos en el teléfono y no confunden dónde se puede pasar.
- [ ] El rendimiento no baja con muchas misiones grandes (Exclusivo).
- [ ] Cada dueño se reconoce por su peinado, sombrero o ropa; las caras cambian al sospechar y perseguir.
- [ ] Los tres perros se distinguen por la raza (basset, terrier, dóberman) a simple vista.

## Sonidos (Fase 5)

- [ ] Ningún sonido se corta, chirría o suena demasiado fuerte comparado con la música.
- [ ] Los pasos no suenan repetitivos; caminando en silencio no se oyen.
- [ ] Los tres perros ladran distinto (terrier agudo, dóberman grave, basset lento).
- [ ] Teléfono, timbre, despertador y corte de luz se reconocen sin mirar la pantalla.
- [ ] El volumen de efectos de Ajustes los controla a todos.

## Mochila del HUD

- [ ] La mochila se ve vacía y caída al empezar, se infla al robar y desborda cuando está llena.
- [ ] La barra de abajo pasa de verde a amarilla (casi llena) y a roja (llena) con "x/y" legible.
- [ ] Al robar, el objeto y "+$" vuelan hasta la mochila y la mochila rebota.
- [ ] El botín ($) se lee debajo de la mochila y no lo tapa el botón de pausa.
- [ ] En pantallas alargadas o con esquinas redondeadas, pausa y mochila no quedan cortadas.

## Rendimiento (contador de FPS)

Activarlo en AJUSTES → CONTADOR DE FPS (queda guardado). Arriba al centro muestra:
`60 FPS · mín 52 · 16.7 ms` = promedio de los últimos 2 s, el peor cuadro y el tiempo por cuadro.
Verde desde 55, amarillo desde 40, rojo abajo (el color sigue al peor cuadro).

- [ ] Jugar una misión chica (m01) y anotar FPS y mínimo.
- [ ] Jugar una mansión grande del Exclusivo (m43, m50: tres perros, cámaras) en una persecución.
- [ ] Salir a otra app y volver: el juego vuelve en pausa y el contador sigue.
- [ ] Anotar modelo del teléfono y los números para el ajuste.

Nota: en las capturas de la computadora (sin GPU, render por software) da ~28 FPS; ese número
no representa un teléfono.

## Capturas para Google Play

```
xvfb-run -a -s "-screen 0 1920x1080x24" $GODOT --path . --rendering-driver opengl3 \
  --resolution 1920x1080 res://tests/tools/screenshots.tscn   # con SHOT_ONLY=store SHOT_DIR=...
```
Después se copian a `store/screenshots/` pasándolas a RGB (Play no acepta transparencia).

## Tutorial y escape automático

- [ ] Partida nueva (o BORRAR PROGRESO): JUGAR abre el tutorial, no la misión 1.
- [ ] Seguir los 8 pasos: caminar, robar el teléfono, abrir la mochila, robar el reloj despacio,
      esconderse en el ropero cuando Don Roberto se despierta, esperar, SALIR y volver a la puerta.
- [ ] La flecha amarilla marca cada objetivo y el texto de abajo cambia al cumplir cada paso.
- [ ] Al pisar el felpudo con el reloj se escapa solo: "¡TUTORIAL COMPLETO!" y SIGUIENTE lleva a la Misión 1.
- [ ] El tutorial no da dinero ni estrellas; el botón TUTORIAL del menú lo repite cuando quieras.
- [ ] En cualquier misión: llegar a la puerta con el objetivo principal termina la misión sin tocar nada.
- [ ] Llegar sin el objetivo: aparece "Te falta: ..." y el botón ESCAPAR para irse igual (sin estrellas).

## Balance (versión 0.9)

- [ ] El tutorial explica el sigilo (bolita dentro del círculo) en el primer paso.
- [ ] Tiempos 35% más cortos: ¿alguna misión queda imposible de terminar a tiempo?
- [ ] Mejoras al doble de precio: con 2–3 misiones no se compra todo.
- [ ] Los dueños ven más lejos y te descubren más rápido: ¿se siente justo?
Para medir de nuevo los tiempos: `res://tests/tools/measure_times.tscn` y después
`python3 tools/design/set_time_limits.py <salida.jsonl> --write`.

## Idioma (inglés)

- [ ] Con el teléfono en español el juego sale en español; en inglés (u otro idioma) sale en inglés.
- [ ] Ajustes → IDIOMA cambia entre AUTOMÁTICO, ESPAÑOL y ENGLISH y la pantalla se actualiza al momento.
- [ ] En inglés: menú, barrios, briefing, tienda, HUD, tutorial, resultados y créditos sin textos en español.
- [ ] En inglés los montos usan coma ($2,350); en español, punto ($2.350).
- [ ] Ningún botón ni texto se sale de la pantalla en inglés.
Capturas en inglés: agregar `SHOT_LANG=en` al comando de capturas (por defecto salen en español).
