# Componentes de terceros

| Componente | Uso | Licencia | Dónde |
|---|---|---|---|
| Godot Engine 4.4.1 | Motor | MIT | https://godotengine.org/license |
| Poing Studios — godot-admob-android v4.1.0 | Puente entre Godot y AdMob (en el APK `robo_express-admob-apk` y en el AAB de publicación) | MIT | https://github.com/poingstudios/godot-admob-android — no está en el repositorio; CI lo descarga y verifica su SHA-256 |
| Google Mobile Ads SDK (`play-services-ads` 24.9.0) y UMP | Anuncios y consentimiento | Términos de Google (no es software libre; uso permitido para apps con AdMob) | https://developers.google.com/admob/terms |

El arte y el sonido son propios, generados por código (ver `assets/README.md`).

Los avisos de licencia MIT de Godot (`Engine.get_license_text()`) y del plugin de Poing Studios
(`data/licenses/poing_godot_admob.txt`) se muestran en el juego: **Ajustes → CRÉDITOS**.

Las imágenes de `store/` se generaron a partir del arte del proyecto; el título del gráfico de
funciones usa la tipografía Inter (SIL Open Font License) solo para dibujarlo en la imagen.
