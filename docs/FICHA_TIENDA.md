# Ficha de Google Play (borrador)

Materiales en `store/` (la carpeta no entra en el juego). Revisar los textos antes de publicar.

## Datos

- **Nombre (máx. 30):** Robo Express
- **Categoría:** Juegos → Casual (alternativa: Aventura)
- **Etiquetas sugeridas:** sigilo, casual, humor, un jugador, sin conexión
- **Precio:** gratis, con anuncios
- **Contacto:** [correo de contacto] · **Política de privacidad:** [URL pública]

## Descripción breve (máx. 80)

> Colate en casas, robá lo que puedas y escapá antes de que te descubran.

(72 caracteres)

## Descripción completa (máx. 4000)

> ¡Bienvenido a Robo Express, el ladrón más torpe y simpático del barrio!
>
> Entrá en casas llenas de dueños distraídos, perros con mal carácter y cámaras de seguridad.
> Robá el objeto que te encargaron, llevate todo lo que entre en tu mochila y volvé a la puerta
> antes de que se termine el tiempo.
>
> 🕵️ SIGILO CON HUMOR
> • Caminá despacio para no hacer ruido o corré cuando te descubran.
> • Escondete en roperos, camas y heladeras.
> • Aprovechá cuando el dueño mira la tele, duerme la siesta o atiende el teléfono.
>
> 🐶 CADA CASA ES UN DESAFÍO
> • Perros dormilones, perros que ladran y perros que te persiguen.
> • Cámaras que giran y alarmas que despiertan a todos.
> • Cortes de luz, visitas inesperadas y despertadores.
>
> ⭐ PROGRESO
> • Ganá hasta 3 estrellas por misión cumpliendo objetivos extra.
> • Vendé el botín y mejorá tu mochila, tus zapatillas y tus guantes.
> • Desbloqueá barrios nuevos con más riesgo… y mejores premios.
>
> 📵 Juego sin conexión. Gratis, con anuncios opcionales que dan premios extra.
> Los anuncios de pantalla completa son pocos y solo aparecen entre misiones.

El juego tiene 50 misiones en 3 barrios (Tranquilo 10, Residencial 15, Exclusivo 25); si se
quiere, la descripción puede decir "50 misiones".

## Gráficos

| Material | Requisito de Play | Archivo |
|---|---|---|
| Icono | 512×512 PNG | `store/icon_512.png` (tu arte) |
| Gráfico de funciones | 1024×500 PNG/JPG | `store/feature_graphic_1024x500.png` (portada recortada + título) |
| Capturas de teléfono | 2 a 8, lado mínimo 320 px | `store/screenshots/01…08` (1920×1080, sin transparencia) |

Las 8 capturas son del juego real, con el arte nuevo. Se generan con
`SHOT_ONLY=store` en `tests/tools/screenshots.tscn` (comando en `docs/PRUEBAS_MANUALES.md`), que arma cada escena
(robo, escondite, persecución, perros, alarma, resultados, barrios, menú) sin textos de consejo.
Orden sugerido para subirlas: 01 menú, 02 robando la corona, 03 escondido, 04 persecución, 05 los tres
perros, 06 alarma, 07 tres estrellas, 08 barrios. El gráfico de funciones no cambió (usa tu portada).

## Clasificación y público

Ver `docs/PLAY_SEGURIDAD_DATOS.md`.
