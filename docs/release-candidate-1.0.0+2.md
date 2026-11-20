# Daily Focus — candidata histórica 1.0.0 (2)

**No usar para la nueva carga:** el responsable confirmó que el código 2 ya fue usado.
La actualización solicitada es 2.0.0 (10); su comprobante será `release-candidate-2.0.0+10.md`.
El archivo genérico `app-release.aab` se regenera y puede no corresponder ya a este hash histórico.

AAB histórico generado y comprobado localmente. **No se subió ni publicó en Google Play.**
La última comprobación publicitaria detectó configuración UMP ausente. Posteriormente el responsable informó que publicó el mensaje para Daily Focus; la nueva comprobación de consentimiento y banner está pendiente. No asumir que el error anterior persiste ni que la publicación demuestra monetización.

## Archivos para entregar

- AAB: `build/app/outputs/bundle/release/app-release.aab`
- Tamaño: 57 085 290 bytes (aprox. 54,4 MiB).
- SHA-256: `ebd3bb38930c166c5a4ccd4ae7c48e0d2631201eb6cb4199ecc414d3a2b811c5`.
- Capturas para teléfono: `assets/play-store/screenshots/upload/01-pomodoro.png`, `02-statistics.png`, `03-settings.png`.
- Ficha ASO y notas: `DESCRIPCIONES_PLAY_STORE.txt`, `NOTAS_VERSION.txt`. Copiar solo los bloques públicos delimitados.

Las tres capturas de carga son PNG RGB de 1560 × 3120. Conservan la captura real del emulador con márgenes laterales; no se inventaron estadísticas ni anuncios. Los originales y la procedencia están en `assets/play-store/screenshots/README.md`. Corresponden a la app debug, no al AAB release instalado.

## Comprobaciones observadas

| Comprobación | Resultado |
| --- | --- |
| `flutter build appbundle --release --no-pub` | Salida 0; AAB generado. |
| `jarsigner -verify` | Salida 0, `jar verified`. |
| Integridad ZIP/CRC y estructura del AAB | Correcta; manifiesto, BundleConfig y firmas presentes. |
| Manifiesto fusionado release | `com.dailyfocus.app.daily_focus`, versión `1.0.0`, código `2`, minSdk `24`, targetSdk `36`, no depurable. |
| Permiso `com.android.vending.BILLING` | Ausente del manifiesto release. |
| `dependencyInsight --dependency com.android.billingclient --configuration releaseRuntimeClasspath` | Salida 0; no hay dependencias coincidentes. |
| Emulador Pixel 6 Pro | Debug compilado/instalado/iniciado; navegación y capturas reales obtenidas. |

La verificación JAR advirtió certificado autofirmado/cadena no confiable, ausencia de timestamp y atributos POSIX. No invalida el resultado criptográfico observado, pero **no comprueba que el certificado coincida con la clave de carga registrada en Play**.

No se instaló el AAB release en un dispositivo ni se certificó su comportamiento completo. No se ejecutó una nueva suite general. Las pruebas funcionales previas del temporizador fueron sobre debug; cierre de proceso, cambio de día y transiciones automáticas conservan límites documentados en el registro de tareas.

## Bloqueo para monetizar

El registro de UMP del emulador informó `Publisher misconfiguration`: no hay formularios configurados para el App ID nativo suministrado. El identificador no se reproduce aquí. La app falla de forma segura y no solicita el banner en ese estado; no se comprobó carga publicitaria ni ingresos.

El responsable informó que el mensaje ya aparece **Publicado** para Daily Focus. Falta comprobar que corresponda al App ID nativo previsto y validar el flujo y las opciones de privacidad con anuncios de prueba, sin pulsar anuncios reales. Si vuelve a aparecer el error, revisar esa asociación en **AdMob → Privacidad y mensajes**; no volver a publicar o cambiar proveedores a ciegas. Los IDs de prueba del banner no sustituyen esta configuración UMP. La aplicación no puede publicar esos mensajes por sí sola.

## Antes de subir

1. Confirmar que el código `2` supere todos los códigos ya cargados en Console; si ya fue usado, generar otro artefacto con un código mayor.
2. Comparar el certificado de carga con Play App Signing. No enviar credenciales por chat ni copiar contraseñas a documentación.
3. Resolver UMP y confirmar la asociación del App ID/unidad de banner de producción con la cuenta, sin inventar identificadores.
4. Publicar/revisar política y contacto reales; completar Seguridad de los datos, anuncios, público y regiones con evidencia del SDK y de la build.
5. Revisar los permisos y declaraciones aplicables y procesar primero el artefacto por el canal de pruebas apropiado. Comprobar en Console el aviso de Billing después del procesamiento; el código local no elimina el aviso por sí solo.

El AAB incorpora la versión `1.0.0+2` que ya estaba editada por el responsable y los indicadores de compatibilidad agregados por el migrador Flutter en `android/gradle.properties`. Esas modificaciones permanecen fuera de los commits de implementación para preservar su estado previo. No se modificó el SDK global ni se hicieron actualizaciones mayores de librerías.

Advertencias no bloqueantes de compilación: plugins pendientes de built-in Kotlin, objetivos Java 8 obsoletos y API/funciones Gradle depreciadas. La compilación actual con Gradle 8.12 terminó correctamente; eso no garantiza compatibilidad con una actualización futura a Gradle 9.
