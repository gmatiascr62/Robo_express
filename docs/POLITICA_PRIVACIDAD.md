# Política de privacidad — Robo Express (BORRADOR)

> **Borrador técnico.** Lo redactó el equipo de desarrollo a partir de lo que hace el código.
> No es asesoramiento legal y **no fue revisado por un abogado ni aprobado por Google**.
> Antes de publicar: completar los datos entre corchetes, revisarlo legalmente, publicarlo en una
> URL pública (por ejemplo GitHub Pages) y poner esa URL en Google Play Console y dentro del juego.

**Última actualización:** [fecha]
**Responsable:** [nombre del desarrollador o estudio] — contacto: [correo de contacto]

## 1. Resumen

Robo Express es un juego gratuito. **No pedimos cuentas, nombre, correo ni ningún dato personal.**
El juego muestra anuncios de Google AdMob, y Google puede recolectar algunos datos del dispositivo
para mostrarlos, medirlos y prevenir fraude, según la elección de consentimiento del usuario.

## 2. Datos que guarda el juego

El progreso se guarda **solo en el dispositivo** (archivo local del juego) y no se envía a nosotros:

- Dinero, estrellas, misiones completadas, mejoras compradas.
- Volúmenes de música y efectos.
- Contadores de anuncios: cuántos bonificados se vieron hoy, cuántas misiones pasaron desde el
  último intersticial, y si se compró "quitar anuncios".

Desinstalar la app o usar **Ajustes → BORRAR PROGRESO** elimina estos datos. La compra "quitar
anuncios" no se pierde: queda en la cuenta de Google Play y se restaura sola.
No tenemos servidores propios ni recibimos estos datos.

## 3. Anuncios (Google AdMob)

Usamos el SDK de Google Mobile Ads (AdMob) y la plataforma de mensajes de usuario (UMP) de Google.
Según la documentación de Google, el SDK puede recolectar y compartir con Google:

- **Identificador de publicidad** del dispositivo (que el usuario puede restablecer o eliminar en
  los ajustes de Android).
- **Dirección IP** (usada para estimar la ubicación aproximada).
- **Información del dispositivo y de la app**: modelo, sistema operativo, idioma, versión de la app.
- **Interacciones con los anuncios** (impresiones, toques) y datos de rendimiento.
- **Registros de errores y diagnóstico** del SDK.

Google usa estos datos para mostrar anuncios, medir su rendimiento, prevenir fraude y abuso y,
si el usuario lo permite, personalizar anuncios. Más información:
- Cómo usa Google la información de sitios o apps que usan sus servicios:
  https://policies.google.com/technologies/partner-sites
- Política de privacidad de Google: https://policies.google.com/privacy

## 4. Consentimiento

En las regiones donde la ley lo exige (Espacio Económico Europeo, Reino Unido, Suiza y otras), el
juego muestra el formulario de consentimiento de Google antes de pedir anuncios.

- Se puede **aceptar o rechazar**. Si se rechaza, el juego funciona igual y solo se muestran
  anuncios limitados o no personalizados.
- Si el formulario no puede mostrarse, el juego no pide anuncios en esa sesión.
- La elección se puede cambiar en **Ajustes → PRIVACIDAD DE ANUNCIOS**.

## 5. Anuncios en el juego

- Los anuncios **bonificados** son voluntarios (botón "VER ANUNCIO"), como máximo 3 por día.
- Los anuncios de pantalla completa (intersticiales) aparecen solo entre misiones y con límites
  de frecuencia. Nunca durante una misión.
- No hay banners.

## 6. Niños

El juego **no está dirigido a menores de 13 años**. No recolectamos a sabiendas datos de niños.
La clasificación de contenido de los anuncios está limitada a "PG" (público general con
orientación parental). [Revisar según el público objetivo declarado en Play Console.]

## 7. Compras

Única compra opcional: **"Quitar anuncios"** (pago único). Quita los anuncios de pantalla
completa entre misiones; los bonificados siguen siendo opcionales. No da ventajas en el juego.

- La procesa **Google Play** (Google Play Billing Library). Pago, cuenta y medios de pago los
  gestiona Google.
- **No recibimos datos de pago ni personales** y no tenemos servidores: el juego solo le pregunta a
  Google Play, desde el dispositivo, si la cuenta tiene la compra, y guarda en el dispositivo si
  está activa. Se restaura sola al reinstalar o en otro dispositivo (también con
  **RESTAURAR COMPRAS**).
- Los reembolsos se piden a Google Play.

La versión publicada (`web/privacidad.html`, https://robo-express.web.app/privacidad) es la que
vale; este archivo es el borrador de referencia.

## 8. Permisos de Android

- **Internet y estado de red:** para cargar anuncios.
- **Identificador de publicidad (`AD_ID`):** lo declara el SDK de anuncios.
- **Facturación de Google Play (`com.android.vending.BILLING`):** para la compra "Quitar anuncios".
[Revisar la lista final de permisos del APK/AAB de publicación.]

## 9. Derechos

Como no tenemos datos personales asociados a una persona, no podemos identificarte. Para los datos
que trata Google, se pueden ejercer derechos desde https://myaccount.google.com y restablecer el
identificador de publicidad en Android. Consultas: [correo de contacto].

## 10. Cambios

Si esta política cambia, se actualizará la fecha de arriba y la versión publicada en [URL].
