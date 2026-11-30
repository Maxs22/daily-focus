# Daily Focus — candidata 2.0.0 (10)

Nuevo AAB generado tras aumentar la versión y retirar la tarjeta de Plin al desarrollador. **No se subió ni publicó en Google Play.** Sustituye la candidata histórica 1.0.0 (2), cuyo código ya fue usado según el responsable.

## Archivo para cargar

- **AAB versionado:** `build/releases/daily-focus-2.0.0+10.aab`.
- Salida original de Flutter: `build/app/outputs/bundle/release/app-release.aab` (archivo genérico que puede sobrescribirse en otra compilación).
- Tamaño: **57 047 929 bytes**, aproximadamente 54,4 MiB.
- SHA-256: `c170a692e142e96895a41d218a158818f14dd5456494dcd8de1421ab373844a2`.
- La copia versionada coincide byte a byte con la salida verificada de Flutter mediante SHA-256.

## Resultado observado

| Comprobación | Resultado |
| --- | --- |
| `flutter build appbundle --release --no-pub` | Salida 0. |
| `jarsigner -verify` | Salida 0; `jar verified`. |
| ZIP/CRC, BundleConfig, manifiesto y firma presentes | Correctos. |
| Manifiesto release generado | Paquete `com.dailyfocus.app.daily_focus`, versión `2.0.0`, código `10`, minSdk `24`, targetSdk `36`, no depurable. |
| Permiso `com.android.vending.BILLING` | Ausente del manifiesto release. |
| Revisión estática de fuente `ed055ec` | Sin bloqueos; `git diff --check` salida 0. |

La comprobación de firma advierte certificado autofirmado/cadena no confiable, ausencia de timestamp y atributos POSIX. No alteró la salida 0, pero no valida que sea la clave de carga registrada en Play. Verificar esa continuidad en Console.

## Cambios de esta candidata

- `pubspec.yaml` y la versión visible en Configuración actualizados a `2.0.0`; código de compilación `10`.
- Eliminadas la tarjeta de donaciones/Plin, su helper y el import exclusivo. Se preservan los demás ajustes y las opciones de privacidad UMP.
- Sin cambios de dependencias ni de lógica publicitaria en esta unidad. La comprobación anterior de `releaseRuntimeClasspath` no encontró `com.android.billingclient`; el nuevo manifiesto sigue sin permiso de facturación.

## Publicidad y alcance de las pruebas

El responsable publicó el mensaje europeo de Daily Focus en AdMob y posteriormente confirmó que el **banner de prueba** aparece solo en Estadísticas, arriba y sin tapar controles. Es evidencia de ejecución aportada por el usuario, no una prueba independiente de anuncios de producción, ingresos o todas las decisiones de consentimiento.

No se instaló esta build release ni se ejecutó una nueva suite general; la generación y firma sí terminaron correctamente. Los casos de cierre del proceso, cambio de día y transiciones automáticas mantienen los límites documentados. Las capturas de `assets/play-store/screenshots/upload/` provienen de la candidata debug anterior; su README conserva esa procedencia y no las presenta como capturas de este AAB instalado.

## Carga manual

1. Elegir **`daily-focus-2.0.0+10.aab`**, no el artefacto histórico con código 2.
2. Confirmar que 10 supere los códigos ya utilizados y que el certificado corresponda a la clave de carga de la app.
3. Usar solo el bloque público de `NOTAS_VERSION.txt` (306 caracteres) y revisar la ficha ASO preparada en `DESCRIPCIONES_PLAY_STORE.txt`.
4. Revisar estado/habilitación de la app en AdMob, configuración de producción, política pública, Seguridad de los datos, público y permisos. Un anuncio de prueba no garantiza disponibilidad de inventario real.
5. Revisar el procesamiento de Google Play antes de enviar a revisión/publicar. Este trabajo no ejecutó ninguna subida.
