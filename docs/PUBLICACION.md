# Publicar en Google Play

Guía paso a paso de lo que **solo puede hacer el dueño de la cuenta** (crear claves, cuentas y
secrets) y de lo que ya hace el CI. Nada de esto está en el repositorio: ninguna clave, contraseña
ni ID real de AdMob.

## 1. Clave de subida (una sola vez)

En tu computadora (necesita Java), **fuera del repositorio**:

```bash
keytool -genkeypair -v -keystore robo_express_upload.keystore -alias robo_upload \
  -keyalg RSA -keysize 2048 -validity 10000
```

- Guardá el archivo y la contraseña en un lugar seguro (gestor de contraseñas + copia de respaldo).
  Si se pierde, Google permite resetear la clave de subida, pero lleva días.
- Usá **Firma de apps de Google Play** (Play App Signing): Google guarda la clave final y vos solo
  la de subida.

## 2. Secrets en GitHub

Repositorio → **Settings → Secrets and variables → Actions → New repository secret**:

| Secret | Valor |
|---|---|
| `ROBO_UPLOAD_KEYSTORE_BASE64` | El keystore en base64: `base64 -w0 robo_express_upload.keystore` (en Mac: `base64 -i robo_express_upload.keystore`) |
| `ROBO_UPLOAD_KEY_ALIAS` | `robo_upload` (o el alias que usaste) |
| `ROBO_UPLOAD_KEYSTORE_PASSWORD` | La contraseña (Godot usa la misma para el almacén y la clave) |
| `ROBO_ADMOB_APP_ID` | `ca-app-pub-…~…` de tu app en AdMob |
| `ROBO_ADMOB_REWARDED_ID` | `ca-app-pub-…/…` del bloque bonificado |
| `ROBO_ADMOB_INTERSTITIAL_ID` | `ca-app-pub-…/…` del bloque intersticial |

Si usaste contraseñas distintas para el almacén y la clave, regenerala con la misma: Godot recibe una sola.

## 3. Compilar el AAB

El workflow **Android APK** compila en cada push un AAB de publicación:

| Situación | Artifact | ¿Sirve para Play? |
|---|---|---|
| Sin los secrets de firma | `robo_express-aab-temporal-anuncios-prueba` | No (clave temporal) |
| Con los secrets de firma, push normal | `robo_express-aab-subida-anuncios-prueba` | Sí, para **prueba interna** (anuncios de prueba) |
| Lanzado a mano con **ids_reales** | `robo_express-aab-subida-anuncios-reales` | Sí, para producción |

Para la versión con anuncios reales: **Actions → Android APK → Run workflow →** marcar
`ids_reales`. El script `tools/release/set_ad_ids.py` escribe los IDs en `data/ads.json` solo en
la máquina del CI, valida su formato y rechaza los de prueba de Google.

**Nunca** toques tus propios anuncios reales: probá con los APK de prueba o registrá tu teléfono
como dispositivo de prueba en AdMob.

## 4. Antes de cada subida

- Subí `version/code` en los tres presets de `export_presets.cfg` (Play rechaza un número repetido)
  y `version/name` + `config/version` en `project.godot`.
- `targetSdk`/`compileSdk` 36 los pone el CI al compilar el AAB (paso "Preparar compilación de
  publicación"). Si Google sube el requisito, cambiar ese número.

## 5. Play Console (una sola vez)

1. Crear la app: nombre "Robo Express", idioma español, **juego**, **gratis**.
2. Contenido de la app (ver `docs/PLAY_SEGURIDAD_DATOS.md`): política de privacidad (URL pública),
   anuncios = sí, ID de publicidad, seguridad de los datos, público objetivo (13+), cuestionario de
   clasificación.
3. Ficha de la tienda (ver `docs/FICHA_TIENDA.md`): textos, icono 512×512, gráfico de funciones
   1024×500, capturas.
4. Prueba interna: subir el AAB, agregar testers, instalar desde Play y probar.
5. Cuentas personales nuevas: Google exige una **prueba cerrada con al menos 12 testers durante
   14 días** antes de producción (verificar el requisito vigente en Play Console).
6. AdMob: vincular la app de Play, configurar el mensaje de consentimiento (GDPR) en
   **Privacidad y mensajes**, publicar `app-ads.txt` en tu sitio.

## 6. Sitio web: política de privacidad (Firebase Hosting, gratis)

La política ya está escrita en `web/privacidad.html` (español e inglés, elige el idioma del teléfono).
El workflow **Sitio web (Firebase Hosting)** publica la carpeta `web/` cada vez que cambia en `main`
(o a mano desde Actions → Run workflow). Funciona aunque el repo sea privado.

Una sola vez, en tu cuenta:

1. https://console.firebase.google.com → **Agregar proyecto** → nombre `robo-express`
   (Google Analytics: no hace falta). Anotá el **ID del proyecto** (por ejemplo `robo-express-1a2b3`).
   Plan Spark (gratis).
2. En el proyecto: **Compilación → Hosting → Comenzar** (podés saltear los pasos de la CLI).
3. **Configuración del proyecto (engranaje) → Cuentas de servicio → Generar nueva clave privada**:
   se descarga un JSON. No lo subas al repo.
4. En GitHub, repo → **Settings → Secrets and variables → Actions**:
   - pestaña **Secrets** → New repository secret `FIREBASE_SERVICE_ACCOUNT_ROBO_EXPRESS` = el contenido
     completo del JSON. Después borrá el archivo de tu computadora.
5. Actions → **Sitio web (Firebase Hosting)** → Run workflow.

El proyecto es `robo-express` (ya está escrito en el workflow). Queda en `https://robo-express.web.app/privacidad`. Esa URL va en Play Console y en `data/app.json` →
`privacy_url` (así aparece el botón **POLÍTICA DE PRIVACIDAD** en Ajustes).
`web/app-ads.txt` (cuenta de AdMob `pub-8878320080163734`) se publica en
`https://robo-express.web.app/app-ads.txt`. AdMob lo busca en el sitio web de la ficha de Play
(Configuración de la tienda → sitio web: `https://robo-express.web.app`) y lo verifica cuando la app
está publicada; puede tardar hasta 24 h en marcarse como verificado.

## Qué está verificado

- El CI compila el AAB, verifica la firma (`jarsigner`), que no sea depurable y el manifiesto con
  `bundletool` (paquete, versión, SDK, App ID de AdMob).
- **No verificado:** subirlo a Play Console, la revisión de Google y la firma con tu clave real
  (requieren tu cuenta).
