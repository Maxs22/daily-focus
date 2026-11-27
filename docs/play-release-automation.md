# Publicación automática en Google Play

## Configuración rápida (sin publicar durante el setup)

1. Resolver los pendientes de [preparación de Console](play-console-release.md).
   Su aviso **«No publicar todavía» sigue vigente**: crear este pipeline no resuelve
   firma, políticas, ficha, consentimiento, verificación en dispositivo ni permisos.
2. Habilitar Android Publisher API en el proyecto de Google Cloud correspondiente.
   Crear una cuenta de servicio y otorgarle acceso en Play Console **solo a
   `com.dailyfocus.app.daily_focus`**, con permisos para publicar en producción.
   No conceder administración global de la cuenta si no es necesaria. Completar
   el alta inicial de la app y cualquier requisito manual de Play antes del primer uso.
3. Crear el environment de GitHub **`production`** y sus secrets de la tabla.
   Para el lanzamiento totalmente automático elegido, no configurar revisores
   obligatorios ni esperas manuales; permitir los tags de versión en las reglas del
   environment. Proteger `main`, el workflow y la creación de tags mediante reglas
   del repositorio y acceso limitado. Un tag puede ejecutar su propio workflow:
   la comprobación de ascendencia no sustituye estas protecciones.
4. Revisar permisos, firma y versión; integrar los cambios en `main`. No crear ni
   subir un tag hasta autorizar de verdad el lanzamiento. **Subir un tag válido es
   una orden real de lanzamiento automático a producción**, no un ensayo.

| Secret de `production` | Contenido |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Keystore de **carga** existente codificado en base64, sin saltos de línea |
| `ANDROID_STORE_PASSWORD` | Contraseña del keystore |
| `ANDROID_KEY_PASSWORD` | Contraseña de la clave |
| `ANDROID_KEY_ALIAS` | Alias de la clave de carga |
| `PLAY_SERVICE_ACCOUNT_JSON` | JSON completo de la cuenta de servicio autorizada |

Configurar los valores mediante interfaces seguras, no en commits, argumentos de
shell, logs ni conversaciones. Base64 no cifra. El certificado de la clave de
**carga** debe coincidir con el aceptado para esta app: no crear una nueva clave
para reemplazarlo sin un procedimiento autorizado. Play App Signing utiliza otra
clave para firmar la distribución; no confundir ambas identidades.

## Tags, validación y consecuencias

Solo `push` de tags `v*` dispara el workflow; no hay publicación por push de rama
ni ejecución manual. El formato aceptado es exactamente `vX.Y.Z+N`: enteros ASCII,
componentes X/Y/Z no negativos, sin ceros iniciales salvo `0`; N positivo sin ceros
iniciales, máximo **2100000000**. Sin prerelease, espacios ni sufijos.
Por ejemplo, `v2.0.1+11` produce `versionName=2.0.1`, `versionCode=11` mediante
`--build-name` y `--build-number`, sin editar `pubspec.yaml`. `v2.0.1`, `v2.0.1+0`
y `v2.0.1+2100000001` fallan antes de preparar credenciales.

El commit etiquetado debe ser ancestro de `origin/main` recién obtenido; también
puede ser su punta actual. El historial completo permite tags anotados y ligeros.
**N debe ser único y mayor que todos los códigos ya cargados en Play**, incluso
los de otros canales; comprobarlo en Console. El pipeline no consulta ese máximo
ni puede garantizar la aceptación de Play. No reutilizar códigos ni mover tags
para reintentar una carga aceptada. La concurrencia de producción no cancela una
publicación en curso; no usarla como cola garantizada de múltiples lanzamientos.

## Puertas y tratamiento de credenciales

La ejecución usa checkout sin credenciales persistentes, permisos `contents: read`,
Java Temurin 17 y Flutter 3.44.4, con acciones fijadas por SHA. Tras validar tag y
ascendencia, genera ambos assets `.env` solo con IDs públicos de AdMob de Android:
producción `ca-app-pub-9060321586438242~1420669787` y banner
`ca-app-pub-9060321586438242/1635859645`; desarrollo usa los IDs de prueba de Google.
iOS se omite para conservar los fallbacks existentes. Nunca se empaqueta un secret
ni se copia un `.env` privado. La prueba de onboarding usa almacenamiento temporal
y un tema sin descargas; no altera el comportamiento de la app.

`flutter test` completo es obligatorio: un fallo bloquea preparación de firma,
build y upload. Después se crea `android/key.properties` y un directorio privado
bajo `runner.temp` con keystore y JSON. El helper stdlib `scripts/play_release.py`
es exclusivo de CI en checkout limpio; rechaza sobrescribir archivos existentes.
Sus modos son `validate-tag TAG` (salida `version_name`/`version_code`),
`prepare-config`, `prepare-signing` y `cleanup`. Los últimos dos requieren
`PLAY_RELEASE_TEMP` absoluto; la firma consume únicamente los cinco secrets de la
tabla por entorno del paso. No ejecutar esos modos sobre credenciales locales.
El paso `always()` elimina propiedades de firma propias y archivos temporales,
incluso tras fallar build/upload; una terminación abrupta del runner no garantiza
que se ejecute, por eso se usan runners hospedados efímeros. No se publican
artefactos de diagnóstico, logs de secretos ni caches de credenciales.

Se compila el paquete original y se carga únicamente
`build/app/outputs/bundle/release/app-release.aab` a **production**, con
`status: completed` y `changesNotSentForReview: false`: se solicita revisión, no
se aplica el workaround de dejar cambios sin enviar. Google puede rechazar o
retrasar la revisión; managed publishing puede retener cambios aprobados hasta
una acción manual. Revisar esa configuración en Console si se espera publicación
sin intervención. Automatizar no garantiza cumplimiento de políticas ni elimina
requisitos de pruebas o elegibilidad de la cuenta. Un error de API debe resolverse
según la causa; no saltar tests ni cambiar silenciosamente la semántica de revisión.

Referencias: [upload-google-play](https://github.com/r0adkll/upload-google-play),
[Android Publisher: inicio](https://developers.google.com/android-publisher/getting_started).
Prueba local segura del helper: `python -m unittest discover -s test -p test_play_release.py -v`
(utiliza exclusivamente credenciales ficticias y directorios temporales).
