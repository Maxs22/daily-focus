# Capturas reales para Google Play

## Procedencia

Capturas directas del emulador de PC Pixel_6_Pro (Android, orientación vertical), realizadas con `adb exec-out screencap -p` sobre Daily Focus en primer plano. Corresponden al candidato **debug**, paquete `com.dailyfocus.app.daily_focus.debug`; no son capturas del AAB firmado ni certifican su comportamiento.

Los originales de esta carpeta no se retocaron, recortaron ni compusieron. Las copias de `upload/` solo añaden márgenes laterales para cumplir la proporción general: conservan todos los píxeles originales sin estirar ni recortar. No se inyectaron estadísticas, anuncios, reseñas ni datos simulados. No contienen identificadores personales. El texto «Preparar un examen» se escribió mediante la interfaz normal, únicamente en el emulador. Los ceros son el estado real de esta instalación; no se completó ninguna sesión durante la captura.

## Archivos

Todos los archivos son PNG originales, 1440 × 3120 píxeles. Se verificó su decodificación completa y se inspeccionaron visualmente.

| Archivo | Bytes | Contenido |
| --- | ---: | --- |
| `01-pomodoro.png` | 380764 | Temporizador detenido en 25:00, meta 0/8, sin tarea. |
| `02-statistics.png` | 153827 | Resumen real en cero y estado «No hay datos para mostrar». |
| `03-settings.png` | 190539 | Duraciones 25/5/15 y selección de colores en tema oscuro. |
| `04-task-focus.png` | 332666 | Tarea «Preparar un examen», contadores en cero y temporizador sin iniciar. Opcional: la tarjeta ampliada deja parcialmente oculto el pie del temporizador detrás de la navegación, tal como lo muestra la app. |

Orden sugerido: 01, 02 y 03. La 04 es material adicional, no una sustitución retocada de la primera.

## Observaciones de ejecución y publicidad

- Se completó la introducción mediante sus botones normales. Se denegó el permiso opcional de notificaciones; no se concedió acceso invasivo.
- Al comenzar apareció «IU del sistema no responde» del emulador. Se pulsó «Esperar»; el diálogo desapareció y no forma parte de ninguna captura. No se cerró ni se borró ninguna app.
- La navegación Pomodoro → Estadísticas → Ajustes → Pomodoro y otra ida/vuelta a Estadísticas funcionó durante esta sesión.
- No se observó ningún banner en Pomodoro ni en la vista inicial de Ajustes. Tampoco se observó un banner cargado en Estadísticas ni un intersticial durante la navegación realizada.
- No apareció una elección de privacidad UMP durante el recorrido. No se aceptó ni rechazó consentimiento publicitario y no se pulsaron anuncios. La ausencia de banner no demuestra el estado del consentimiento ni identifica una causa de red/configuración.
- El candidato debug/profile utiliza inventario de prueba según la implementación del proyecto. Aquí no se observó ningún anuncio cargado; estas capturas no prueban inventario real, ingresos, comportamiento release ni cumplimiento integral del consentimiento. No se comprobó el flujo de finalización de sesión ni sus posibles anuncios en esta tarea.
- Se conservaron las duraciones 25/5/15 y no se cambiaron opciones de inicio automático. El temporizador quedó sin iniciar, con el texto demostrativo conservado.

## Uso en la ficha

Las tres capturas principales son material de teléfono, no de tablet. Los originales 1440 × 3120 tienen proporción ≈ 2,17:1 y no deben subirse directamente si Console exige el máximo general 2:1.

**Usar las tres copias de `upload/`:** PNG RGB de 1560 × 3120, proporción 2:1. Solo se añadieron 60 píxeles de margen a cada lado; no se alteró la resolución del emulador ni se recortó, estiró u ocultó contenido. Se verificaron decodificación, límites 320–3840 px y coincidencia exacta del área central con el original. La captura opcional 04 no está incluida en `upload/` por su contenido parcialmente oculto.

Referencia oficial: https://support.google.com/googleplay/android-developer/answer/9866151?hl=en . Cumplir estos límites técnicos no garantiza aceptación en Console ni elegibilidad para promociones con otros requisitos.

La generación y comprobación del AAB firmado pertenece a la tarea de release separada. No se ejecutó compilación, subida, publicación ni modificación de la aplicación para obtener estas imágenes. El responsable debe revisar las capturas y los requisitos vigentes de Play Console, así como el artefacto release, código de versión, firma, ficha, política de privacidad y Seguridad de los datos antes de publicar. Las imágenes no garantizan aprobación ni posicionamiento.
