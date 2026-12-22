# Google Play — Seguridad de los datos, público y clasificación (BORRADOR)

> Preparado a partir del código y de la documentación pública de Google sobre el SDK de anuncios.
> **No es una aprobación de Google** ni asesoramiento legal. Volver a revisar con el APK/AAB final
> (SDK, permisos y versión pueden cambiar) y con la guía oficial vigente:
> https://developers.google.com/admob/android/privacy/play-data-disclosure

## Datos del propio juego

- El progreso queda **en el dispositivo**; no hay servidores propios ni cuentas.
- No se envía nada propio por red. Lo único que usa red es el SDK de anuncios de Google.

## Respuestas sugeridas para el formulario "Seguridad de los datos"

**¿La app recolecta o comparte datos de usuario?** Sí (por el SDK de Google Mobile Ads).
**¿Los datos están encriptados en tránsito?** Sí (el SDK usa HTTPS).
**¿Se puede pedir que se borren?** Los datos locales: sí (desinstalar o Ajustes → BORRAR PROGRESO).
Los de Google: se gestionan desde la cuenta de Google / restableciendo el ID de publicidad.

| Tipo de dato (Play) | ¿Recolectado? | ¿Compartido? | Para qué | ¿Opcional? |
|---|---|---|---|---|
| Identificadores del dispositivo u otros (ID de publicidad, App Set ID) | Sí (SDK) | Sí, con Google | Publicidad o marketing, Analíticas, Prevención de fraude y seguridad | No (necesario para anuncios) |
| Ubicación aproximada (derivada de la IP) | Sí (SDK) | Sí, con Google | Publicidad o marketing, Prevención de fraude | No |
| Actividad en la app: interacciones con anuncios | Sí (SDK) | Sí, con Google | Publicidad, Analíticas | No |
| Información y rendimiento de la app: registros de fallas y diagnóstico | Sí (SDK) | Sí, con Google | Analíticas, Prevención de fraude | No |
| Información personal (nombre, correo, etc.) | No | No | — | — |
| Información financiera | No (la compra futura la procesa Google Play) | No | — | — |
| Fotos, audio, contactos, mensajes, salud, archivos | No | No | — | — |

Verificar la tabla contra la página oficial de Google para la versión exacta del SDK
(`play-services-ads` 24.9.0 en el plugin v4.1.0).

## Declaración de anuncios

- **¿Contiene anuncios?** Sí.
- **ID de publicidad:** sí se usa (SDK de anuncios). Declararlo en Play Console
  (Contenido de la app → ID de publicidad → "Publicidad o marketing").

## Público objetivo y contenido

Recomendación (decisión final del responsable):

- **Público objetivo:** 13 años o más (13–15, 16–17, 18+). **No** seleccionar menores de 13:
  el juego no está diseñado para niños y usa anuncios personalizables. Si se incluyeran menores de
  13 habría que cumplir la política de Familias (SDK de anuncios certificado para familias,
  `tag_for_child_directed_treatment`, sin ID de publicidad, etc.), que no está implementado.
- **¿Puede atraer a niños sin querer?** Estilo caricaturesco: responder honestamente; si Play lo
  considera atractivo para niños puede pedir más requisitos.
- **Clasificación máxima de anuncios:** `PG` (en `data/ads.json` → `max_ad_content_rating`).
  Conviene fijar también el mismo límite en la consola de AdMob.

## Cuestionario de clasificación (IARC) — orientación

- Temática: robos cómicos sin violencia explícita. No hay sangre, armas que se usen, lenguaje
  ofensivo, drogas, apuestas ni contenido sexual. Ser atrapado solo termina la misión.
- Interacción entre usuarios, chat o contenido generado por usuarios: **no**.
- Compras dentro de la app: **no** por ahora (sí cuando exista "quitar anuncios").
- La clasificación resultante la decide el cuestionario; no está garantizada.

## Antes de enviar a revisión (checklist)

- [ ] Política de privacidad publicada en una URL pública y cargada en Play Console.
- [ ] Enlace a la política dentro del juego (Ajustes) — pendiente Fase 5.
- [ ] Formulario de seguridad de datos completado con la tabla revisada.
- [ ] Declaración de anuncios e ID de publicidad.
- [ ] Público objetivo y cuestionario de contenido.
- [ ] IDs reales de AdMob inyectados solo en la compilación de publicación (ver `ANUNCIOS.md`).
- [ ] Mensaje GDPR configurado y publicado en AdMob → Privacidad y mensajes (si no, UMP no muestra formulario).
- [ ] `app-ads.txt` en el sitio del desarrollador.
