# Google Play: pendientes antes de subir Daily Focus

**No publicar todavía.** Esta revisión editorial es estática: no ejecuta tests, análisis,
Gradle, scripts ni builds. La build candidata se gestiona por separado; aquí no se acredita
un AAB nuevo verificado ni garantía de cumplimiento.
La decisión de lanzamiento y las respuestas de Console corresponden al responsable humano.

## Ruta de revisión

1. Resolver firma y continuidad de la app existente, sin compartir credenciales.
2. Revisar datos, anuncios, público y consentimiento con el SDK efectivo.
3. Publicar la política real y completar Console manualmente con evidencia.
4. Cuando se autorice, compilar y verificar en dispositivo antes de subir a un canal adecuado.

## Firma y entorno de release

- [ ] Confirmar acceso seguro a `android/key.properties` y al keystore correcto.
  Las propiedades requeridas son `storeFile`, `storePassword`, `keyAlias` y `keyPassword`:
  deben existir y no estar en blanco. No pegarlas en documentación, logs ni chat.
- [ ] Comprobar la ruta de `storeFile`: Gradle resuelve rutas relativas desde `android/app`,
  no desde la raíz ni desde `android/key.properties`. No se impone un nombre de keystore.
- [ ] Comparar el certificado público de carga con Play App Signing y la app existente.
  Distinguir certificado de carga de certificado de firma de aplicación. La mera existencia
  del archivo no valida contraseñas, alias, identidad ni aceptación por Play.
- [ ] Revisar la documentación de firma expuesta, incluido `LISTO_PARA_SUBIR.txt`, mediante
  un responsable autorizado en un entorno seguro. No se abrió en esta revisión. Evaluar
  exposición e historial y las medidas de seguridad necesarias; no copiar valores ni
  cambiar credenciales automáticamente. Un `.gitignore` no elimina historial publicado.
- [ ] Confirmar Flutter, Java, Android SDK y configuración local ya operativos.
  La validación Gradle puede necesitar herramientas/dependencias antes de llegar a la firma.
- [ ] Verificar el nivel SDK efectivo del artefacto y requisitos vigentes de Play.
  `compileSdk`, `minSdk` y `targetSdk` se heredan de Flutter en Gradle; no se deduce un
  nivel numérico ni compatibilidad de publicación sin comprobar el entorno y el artefacto.
- [ ] Comparar `versionCode` con la versión más alta ya cargada en Console, y comprobar
  `versionName` y application ID. El cambio humano de versión en `pubspec.yaml` se conserva;
  no demuestra que Play acepte el siguiente código.

### Contrato del script (no ejecutado aquí)

Desde la raíz, `scripts/build_release.ps1` conserva `-type apk|appbundle|both`
(predeterminado: `appbundle`), `-clean` y `-analyze`.

| Situación | Comportamiento previsto por el código |
|---|---|
| Falta `android/key.properties` | Salida 1 antes de ejecutar herramientas; nunca firma debug |
| Configuración ilegible/incompleta o keystore ausente | La tarea Gradle `:app:validateReleaseSigning` rechaza la firma sin imprimir valores |
| Error de Flutter/Gradle o comando no disponible | Salida 1; no continuar ni reutilizar artefactos antiguos |
| `-clean` | `flutter clean` tras validar firma, luego `flutter pub get` |
| `-analyze` | `--analyze-size` solo para APK; no ejecuta `flutter analyze` |
| `-type both` | APK primero; si falla, no compila el bundle |
| Artefacto esperado ausente | Fallo, aunque el comando nativo devolviera cero |

El script reutiliza la validación de Gradle para no interpretar Java Properties de otra
forma. Esa tarea comprueba presencia/no blancos y existencia del archivo, no su validez
criptográfica. Las tareas release dependen de esa validación y solo usan firma release;
las tareas debug no dependen de ella y conservan su firma de desarrollo.
Un mensaje de build correcto no equivale a autorización para publicar.

## Datos, publicidad y consentimiento: revisión manual obligatoria

| Evidencia del código | Consecuencia para la declaración |
|---|---|
| SQLite y GetStorage locales, sin cifrado propio | No afirmar que la app cifra esos datos ni confundir almacenamiento local con Data safety |
| SyncService en modo local | No prometer sincronización, análisis o push mediante Firebase |
| Restablecimiento de preferencias | No describirlo como borrado de sesiones/tareas |
| Sin exportación de estadísticas ni borrado integral conectados a la interfaz | No prometer esas funciones |
| Banners en Pomodoro y Estadísticas, intersticial en Intervalos; sin banners en Configuración | Puede haber recopilación/transmisión a Google; no declarar «solo datos anónimos/agregados» |
| Actualización UMP y formulario si corresponde antes de solicitudes; puerta `canRequestAds` | Un fallo inicial de red/consentimiento bloquea anuncios; no demuestra cumplimiento ni que todos los rechazos impidan anuncios limitados |
| Opciones de privacidad en Configuración si UMP las requiere | Verificar su presencia y efecto en la build con mensajes publicados; no prometer un opt-out universal |
| Sin nuevas métricas de adquisición o retención | No confundir estadísticas locales con analítica implementada |

- [ ] Inventariar versión efectiva de Google Mobile Ads y configuración de anuncios.
  El responsable debe verificar en AdMob/Console que la cuenta, los IDs de producción
  existentes y la app nativa coincidan. No inventar IDs, abrir archivos secretos ni
  copiar identificadores o credenciales a documentación/logs.
- [ ] Consultar documentación vigente del SDK y de Google para determinar datos tratados,
  finalidades, transmisión, conservación y controles. No inventar categorías exactas.
- [ ] Completar **Data safety** manualmente según la build distribuida y sus terceros.
  No deducir respuestas de los datos locales ni copiar cuestionarios existentes sin revisión.
- [ ] Definir público objetivo y regiones; revisar clasificación de contenido, publicidad,
  menores y requisitos de consentimiento aplicables. No asumir «todas las edades».
- [ ] Configurar y publicar los mensajes UMP necesarios en AdMob, con política pública
  y contacto reales, para el público y las regiones elegidos. El flujo implementado no
  sustituye esta configuración ni acredita elegibilidad publicitaria o cumplimiento legal.
- [ ] Verificar en la build actualización/formulario UMP antes de solicitudes, fallo
  inicial de red/consentimiento sin anuncios, puerta `canRequestAds` y reapertura de
  opciones de privacidad cuando el SDK la requiera. Rechazar personalización puede
  permitir anuncios limitados; no prometer que todo rechazo elimina todos los anuncios.
- [ ] Usar solo anuncios de prueba para comprobaciones; no interactuar con anuncios de
  producción. Confirmar banners en Pomodoro y Estadísticas, e intersticial solo en Intervalos.
  No se han demostrado ingresos ni disponibilidad de inventario.

## Política y ficha pública

- [ ] Revisar `index.html`, añadir fecha de vigencia al publicar y un contacto público real
  validado por el responsable. Se conserva MaxsDev; no se inventó email ni URL.
- [ ] Publicar esa política en una URL accesible sin login y comprobar que Console y la
  app remitan a la versión correcta donde corresponda. Un HTML local no prueba publicación.
- [ ] Corregir cualquier diferencia entre política, comportamiento efectivo, anuncios y
  declaraciones. No prometer exportación, borrado total, cifrado ni opt-out inexistentes.
- [ ] Validar textos, capturas y assets contra funciones reales. Las capturas reales
  solicitadas del emulador en `assets/play-store/screenshots/` siguen pendientes hasta
  su entrega; no sustituirlas por maquetas ni asumir existencia. Usar la ficha aceptada
  de `DESCRIPCIONES_PLAY_STORE.txt`, sin garantías de ranking ni ingresos.
- [ ] Una vez autorizada la verificación funcional, comprobar firma, arranque, temporizador,
  notificaciones, persistencia y anuncios en dispositivo, además de requisitos de pruebas
  específicos de la cuenta. No se realizó esa verificación ni se subió nada en esta tarea.
