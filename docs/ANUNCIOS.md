# Anuncios (Fase 4)

Robo Express es gratis y se financia con anuncios **opcionales y poco frecuentes**.
Este documento explica cómo está armado, cómo probarlo y qué falta para publicar.

> Todo lo que hay en el repositorio usa los **identificadores de prueba públicos de Google**.
> No generan ingresos y no hace falta ninguna cuenta para probarlos.

## Arquitectura

```
UI (resultados, tienda, ajustes) ──► AdManager (autoload) ──► AdProvider
                                         │                     ├─ AdMobProvider   (Android con plugin)
                                         │                     ├─ MockAdProvider  (PC / APK sin SDK, depuración)
                                         │                     └─ AdProvider base (desactivado: nunca hay anuncios)
                                         └─ AdPolicy (reglas puras, probadas unitariamente)
```

| Pieza | Archivo | Qué hace |
|---|---|---|
| Configuración | `data/ads.json` | Activar/desactivar, IDs de prueba, límites. |
| Reglas | `scripts/monetization/ad_policy.gd` | Bonificados por día, cuándo se permite un intersticial. Sin estado propio: lee y escribe el bloque `ads` del guardado. |
| Gestor | `autoload/ad_manager.gd` | Elige el proveedor, aplica reglas, entrega recompensas, registra eventos. Las pantallas solo hablan con él. |
| Proveedor base | `scripts/monetization/ad_provider.gd` | Interfaz (señales `*_loaded/failed/earned/shown/closed`). Sin anuncios. |
| Simulado | `scripts/monetization/mock_ad_provider.gd` | Pantalla "ANUNCIO DE PRUEBA (SIMULADO)" (bonificado 5 s, intersticial 2 s). Modos automáticos para pruebas. |
| AdMob | `scripts/monetization/admob_provider.gd` | Consentimiento UMP → inicialización → carga. Reintentos a los 10/30/60/120 s. |
| Compra "quitar anuncios" | `scripts/monetization/billing_service.gd` | **Solo interfaz**, no implementada (ver abajo). |
| Botón de oferta | `scripts/ui/rewarded_offer.gd` | "VER ANUNCIO: +$X · Opcional · quedan N hoy". Se oculta si no hay anuncio cargado o no quedan. |
| Exportación | `addons/robo_admob/` | Plugin de exportación: agrega las librerías del SDK y el App ID al manifiesto. |

### Cómo se elige el proveedor

1. Si `enabled` es `false` en `ads.json`, se pasa `--no-ads` o existe la variable `ROBO_NO_ADS` → **sin anuncios**.
2. Si el juego corre en Android y el plugin de AdMob está incluido → **AdMob**.
3. Si es una compilación de depuración y `simulate_on_desktop` es `true` → **simulado**.
4. En cualquier otro caso → sin anuncios. El juego nunca depende de que haya un anuncio.

En compilaciones de depuración, Ajustes muestra el proveedor activo junto a la versión.

## Reglas implementadas

### Bonificados (voluntarios)

- Solo se ofrecen en **resultados** y en la **tienda**. Nunca durante la misión.
- Recompensa según el barrio: Tranquilo $250, Residencial $500, Exclusivo $800.
  En la tienda se usa el barrio de la próxima misión.
- Máximo **3 por día** (fecha local), guardado en el archivo de partida.
- La plata se entrega **solo cuando el SDK confirma la recompensa** (`on_user_earned_reward`).
  Abrir o cerrar el anuncio no paga. Si la señal llega repetida, se paga una sola vez.
- Si no hay anuncio cargado, el botón no aparece y todo sigue igual.

### Intersticiales

Solo se intentan al salir de la pantalla de resultados (REPETIR, TIENDA, SIGUIENTE o MENÚ),
y nunca bloquean: si no hay anuncio listo, se navega al instante.

| Regla | Valor (`ads.json`) |
|---|---|
| Sin intersticiales en las primeras misiones terminadas de la instalación | 3 (`first_free_missions`) |
| Como mucho uno cada N misiones terminadas | 3 (`every_n_missions`) |
| Separación mínima | 300 s (`min_gap_seconds`) |
| Máximo por sesión | 4 (`max_per_session`) |
| No apenas se abre la app | 60 s (`min_session_seconds`) |
| No después de un bonificado | 300 s (`after_rewarded_seconds`) |
| Nunca durante la misión, la pausa ni antes de terminar el tutorial | fijo |

Con estos valores, el primer intersticial puede aparecer recién al terminar la **misión 4**
(y si pasaron 60 s desde que se abrió la app). No hay banners.

### Registro de eventos

`AdManager` guarda los últimos 60 eventos (carga, error, impresión, recompensa, cierre,
intersticial bloqueado y por qué) y en depuración los imprime con el prefijo `AdManager [hora]`.
En Android se ven con:

```bash
adb logcat -s godot | grep AdManager
```

## Consentimiento (UMP)

Flujo en `AdMobProvider` al iniciar:

1. Se pide el estado de consentimiento (`ConsentInformation.update`).
2. Si es **requerido** (EEE, Reino Unido, Suiza, etc.) y hay formulario, se muestra.
3. Si después de eso sigue sin consentimiento (el formulario falló o no se pudo mostrar),
   **no se piden anuncios** en toda la sesión.
4. Si el usuario **rechaza** dentro del formulario, UMP guarda la elección y el SDK solo sirve
   anuncios limitados/no personalizados. El juego funciona igual.
5. Recién entonces se inicializa el SDK y se cargan los anuncios.

**Cambiar la elección:** Ajustes muestra **PRIVACIDAD DE ANUNCIOS** cuando hay un formulario
disponible. El plugin usado no expone la API de "opciones de privacidad" de UMP, así que el botón
vuelve a cargar y mostrar el formulario de consentimiento. Fuera de las regiones con formulario el
botón no aparece.

Para probar el formulario fuera de Europa hay que forzar la geografía de depuración de UMP y
registrar el dispositivo de prueba; el plugin lo permite pero no está cableado todavía (pendiente).

## Probar

| Dónde | Cómo | Qué se ve |
|---|---|---|
| PC (editor o `godot --path .`) | Normal | Anuncios simulados con el cartel "SIMULADO". |
| PC sin anuncios | `godot --path . -- --no-ads` o `ROBO_NO_ADS=1` | Nunca aparece el botón ni intersticiales. |
| APK `robo_express-apk` (CI) | Instalar | Igual que en PC: anuncios **simulados**, sin SDK, sin red. |
| APK `robo_express-admob-apk` (CI) | Instalar | **SDK real de Google con anuncios de prueba** ("Test Ad") y consentimiento UMP. |
| Pruebas automáticas | `tests/unit/test_ad_policy.gd`, `tests/integration/test_ads.gd` | Reglas, recompensa única, límites, nada durante la misión. |

## Compilación con el SDK

El plugin de Poing Studios (MIT) **no está en el repositorio** (`addons/admob/` está en
`.gitignore`): el job `apk-admob` de `.github/workflows/android.yml` lo descarga de la release
`v4.1.0` de `poingstudios/godot-admob-android` (para Godot 4.4.1), **verifica su SHA-256** y lo
descomprime en `addons/admob/android/bin`. Luego instala la plantilla Gradle de Godot y exporta el
preset **Android AdMob** (`use_gradle_build`, `minSdk 24`).

Para hacerlo localmente: descargar ese mismo zip, descomprimirlo en `addons/admob/android/bin`,
instalar la plantilla de compilación Android desde el editor y exportar el preset "Android AdMob".

El preset "Android" normal no incluye el SDK: el plugin de exportación solo se activa si encuentra
las librerías.

## IDs reales (Fase 5 — no hecho)

Nunca se guardan en el repositorio. Plan:

1. Crear la app y los bloques (bonificado e intersticial) en AdMob.
2. Guardarlos como **secrets** del repositorio en GitHub (`ROBO_ADMOB_APP_ID`,
   `ROBO_ADMOB_REWARDED_ID`, `ROBO_ADMOB_INTERSTITIAL_ID`).
3. En el job de publicación (no en el de pruebas), antes de exportar:
   - `ROBO_ADMOB_APP_ID` como variable de entorno (el plugin de exportación ya la lee y la pone en
     el manifiesto en lugar del App ID de `ads.json`);
   - reescribir `data/ads.json` en el runner con los IDs reales y `"use_test_ads": false`.
4. Mientras `use_test_ads` sea `true`, `AdMobProvider` usa **siempre** los bloques de prueba de
   Google aunque `ads.json` tenga otros (hay una prueba automática que lo comprueba).
5. Para probar una compilación con IDs reales, registrar el dispositivo en `test_device_ids`
   o en la consola de AdMob: **nunca tocar anuncios reales propios**.

## Compra "quitar anuncios" (preparada, no activa)

`BillingService` define el producto `remove_ads` y `is_available()` devuelve `false`, así que la
tienda no muestra ningún botón de compra. Ya existe el campo `ads.remove_ads_owned` en el guardado y
`AdPolicy` bloquea los intersticiales cuando vale `true`.

Para activarla en la Fase 5 hará falta:

- Un plugin de Google Play Billing para Godot 4.4 con licencia compatible.
- Consultar compras al iniciar (**restaurar**) y marcar `remove_ads_owned` solo para compras en estado
  `PURCHASED` y **reconocidas** (acknowledge) — idealmente verificadas en un servidor propio.
- Debe quitar **solo los intersticiales**: los bonificados siguen disponibles como opción y no
  da ninguna ventaja de juego.
- No se simula la compra en ningún lado.

## Limitaciones conocidas

- Los anuncios reales de prueba y el formulario UMP **no se probaron en un dispositivo** desde
  este entorno: hay que verificarlos instalando `robo_express-admob-apk`.
- El APK con SDK es mucho más pesado (~176 MB en depuración, incluye arm64 y armv7 sin recortar);
  la versión de publicación (AAB) será bastante más chica.
- No hay mediación ni otras redes.
- Ver `docs/POLITICA_PRIVACIDAD.md` y `docs/PLAY_SEGURIDAD_DATOS.md` para cumplimiento.
