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
