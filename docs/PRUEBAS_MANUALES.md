# Pruebas manuales — Fase 1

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
