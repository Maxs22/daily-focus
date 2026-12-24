# Daily Focus: una ficha clara para estudio y trabajo

Posicionar Daily Focus como temporizador Pomodoro para organizar tareas, tiempo de
estudio o trabajo y descansos. La ficha debe explicar funciones reales, no prometer
resultados personales ni el primer puesto en Google Play. Este documento propone
mensajes y medición; no añade SDK, eventos ni cambios de interfaz.

## Ruta rápida

1. Revisar los campos públicos delimitados en [DESCRIPCIONES_PLAY_STORE.txt](../DESCRIPCIONES_PLAY_STORE.txt).
2. Preparar capturas reales de la build destinada a distribución según la tabla siguiente.
3. Validar funciones en dispositivo cuando se autorice, y resolver los
   [pendientes de publicación](play-console-release.md).
4. Registrar la ficha y fecha de cada cambio para comparaciones futuras, sin atribuir
   mejoras a una modificación aislada sin evidencia suficiente.

La revisión actual es estática: no se ejecutaron tests, análisis ni builds. Que una
opción esté implementada no demuestra su funcionamiento en ejecución. Los textos
son borradores para aprobación del responsable, no evidencia de preparación para producción.

## Capturas: mostrar una función por imagen

Usar pantallas de la app real, texto legible y tareas de demostración sin datos
personales. Los rótulos propuestos son mensajes editoriales, no nuevas pantallas.
Las capturas reales solicitadas del emulador están pendientes de entrega en
`assets/play-store/screenshots/`; esta revisión no afirma que existan archivos allí.
No se generaron capturas ni se comprobó su apariencia en esta tarea.

| Orden | Mensaje propuesto | Contenido que debe verse |
|---|---|---|
| 1 | Un bloque para estudiar o trabajar | Pantalla principal con temporizador y tarea de ejemplo |
| 2 | Alterna enfoque y descansos | Selector real de Pomodoro, receso corto y descanso largo |
| 3 | Ajusta los tiempos a tu rutina | Configuración de duraciones y cantidad de pomodoros antes del descanso largo |
| 4 | Sigue tu meta diaria | Progreso de la meta de pomodoros en la pantalla principal |
| 5 | Revisa el tiempo por tarea | Estadísticas: resumen de hoy, distribución y sesiones recientes, con datos de demostración reales |

No fabricar cifras, reseñas, premios ni gráficas semanales o mensuales. No mostrar
nube, exportación o paneles inexistentes. No ocultar anuncios para sugerir una app
sin publicidad; Daily Focus integra AdMob. El modo claro u oscuro puede mostrarse
solo con capturas de la interfaz existente. Comprobar el encuadre y los requisitos
vigentes de Play antes de cargar los archivos.

## Mensajes y evidencia

| Mensaje permitido | Evidencia estática que lo sustenta | Límite |
|---|---|---|
| Duraciones y descansos configurables | `SettingsController.updateShortBreakDuration`, `updateLongBreakDuration` y `PomodoroController.updateSettings` | Verificar cambios en dispositivo antes de publicar |
| Frecuencia del descanso largo | `PomodoroTimer.getNextType` y `_prepareNextTimer` | No limitar el mensaje a cuatro intervalos obligatorios |
| Inicio automático opcional | Preferencias de `SettingsController` y `_completeTimer` | Solo en primer plano; no prometer ciclos continuos con la app cerrada |
| Tareas y meta diaria | `PomodoroController.createTask`, `completeCurrentTask` y `dailyGoalProgress` | No afirmar que mejora la productividad en un porcentaje |
| Resumen de hoy y sesiones recientes | `StatisticsController` y `StatisticsScreen` | No anunciar un panel semanal/mensual ni historial ilimitado |
| Banners en Pomodoro y Estadísticas; intersticial en Intervalos | `AdsService` y `BannerSlot`; sin banners en Intervalos ni Configuración | Pendiente de verificar en la build; no prometer disponibilidad de anuncios ni ingresos |
| Consentimiento antes de solicitudes | Actualización/formulario UMP y puerta `canRequestAds`; opciones de privacidad en Configuración si el SDK las requiere | Un fallo inicial de red/consentimiento bloquea anuncios; rechazar personalización puede permitir anuncios limitados |

El diagnóstico previo y [la revisión de release](play-console-release.md) también
identifican sincronización local, exportación no conectada y pendientes de datos y
consentimiento. No convertir estos pendientes en promesas de la ficha. Las alertas
dependen de permisos y restricciones del dispositivo; no ofrecer garantías absolutas.

## Embudo de medición propuesto, todavía no implementado

Objetivo: distinguir si la ficha atrae instalaciones y si la app resulta útil después.
No hay evidencia aquí de eventos ni de un panel que conecte estas etapas. Las
estadísticas locales de Pomodoro no son analítica de adquisición o retención.

| Etapa | Definición propuesta | Fuente o requisito pendiente |
|---|---|---|
| Vista de ficha | Visitantes de la ficha en el periodo elegido | Consultar informes disponibles de Play Console y su definición exacta |
| Instalación | Adquisiciones atribuibles a la ficha en el mismo periodo | Console, si el informe permite esa segmentación; no confundir con dispositivos activos |
| Primera sesión | Primera sesión de trabajo Pomodoro completada tras instalar | Requiere medición futura, aprobada y validada; no inferirla de una instalación |
| Retorno D1 | Personas de una cohorte de primera sesión que vuelven a usar la app al día siguiente | Requiere medición futura de actividad y cohortes |
| Retorno D7 | Personas de esa cohorte que vuelven a usar la app el séptimo día | Requiere la misma definición de día y una cohorte ya madura |

Antes de instrumentar, acordar consentimiento, minimización, zona horaria,
identificación de cohortes y tratamiento de reinstalaciones. No añadir seguimiento
sin una tarea autorizada ni prometer que estas métricas ya existen. No compartir
títulos de tareas ni datos personales para medir este embudo.

Para una comparación futura:
- Medir conversión vista → instalación solo con numerador y denominador compatibles.
- Medir instalación → primera sesión solo si existe atribución válida; no unir fuentes
  que no permiten esa relación. Informar los datos ausentes como no disponibles.
- Definir D1 y D7 como retorno en esos días exactos, no como retorno acumulado;
  dividir retornos por personas de la cohorte con ventana de observación completa.
- Comparar periodos y segmentos equivalentes (idioma, país y fuente de tráfico),
  anotando cambios de versión, campañas y tamaño de muestra.
- Cambiar una variable editorial a la vez o usar experimentos de ficha cuando Console
  los permita. No fijar objetivos numéricos sin línea base ni garantizar ranking.

## Checklist del responsable

- [ ] Aprobar título, descripción corta y completa, sin copiar notas internas.
- [ ] Confirmar contacto público real de soporte y política accesible; no usar ejemplos.
- [ ] Configurar y publicar mensajes UMP en AdMob, verificar política/contacto públicos,
      publicidad, consentimiento, público y Data safety según la build efectiva.
- [ ] Confirmar cuenta, IDs de producción existentes y app nativa en AdMob/Console sin
      copiar identificadores ni credenciales; la integración no certifica cumplimiento.
- [ ] Validar el comportamiento descrito y preparar capturas reales sin funciones futuras.
- [ ] Revisar [NOTAS_VERSION.txt](../NOTAS_VERSION.txt) contra los cambios del artefacto,
      sin asignar aquí una versión ni publicar automáticamente.
- [ ] Separar informes disponibles de Console de medición futura aún no implementada.

Siguiente paso: completar estos requisitos con el responsable. Ni una ficha más
clara ni esta revisión estática garantizan aprobación, instalaciones o primera posición.
