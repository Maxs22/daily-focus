# Interval training mode
Add an interval (HIIT/Tabata) timer mode to Daily Focus with selectable exercises, phase sounds, and higher-value ads.
Status: planned (exploration done inline; explorer subagent failed with invalid_request).

## Specs
- S1: "una serie de ejercicios cargado seleccionables cuando empezas y arma la rutina"
- S2: "opcion tambien de no mostrar los ejerciios si el usuario no quiere" (toggle "Mostrar ejercicios"; off = pure interval timer)
- S3: "te aparezca un minimo movimiento para saber cual sigue" (show current exercise with minimal 2-pose movement and a "Sigue: X" preview)
- S4: "claro sonido" (distinct sounds per phase: 3-2-1 countdown, work start, rest start, finish; silent/vibration-only option)
- S5: "cuando termina de seleccionar todos los ejercicios ahi no cuando toca comenzar" (interstitial shown when the user confirms the exercise selection, never on "Comenzar", never during a workout)
- S6: "tampoco matarlo a anuncios pero si meter anuncios que dejen mas que los banners" (frequency-capped interstitial, optional rewarded ad, banner stays only in Statistics)
- S7: Exercise content is own list of 15-20 bodyweight exercises with own text; no third-party images (free-exercise-db image license unknown).
- S8: "son palitos ahora y los botones un poco mas grandes me falta mucho de ux / ui" + Gemini mockup approved with "perfecto" (2026-12-11): phase-colored progress ring, big centered pause, segmented round bar, rest card previewing the next exercise, completion summary, routine cards with play and total time. Agreed adjustments: no dead menu/settings icons, single close (X) with exit confirmation, Skip touch target >= 56dp, fixed phase colors independent of theme.
- S9: "necesitamos sonido para cuando empieza el ejericicio y cuando esta por terminar" (audible beeps: 3-2-1 before each phase end, tone at work start).

## Tasks
- T1 (S1,S2,S7): Exercise + routine models and built-in library, tests first. Route: inline. Commit: c8f8f25
- T2 (S1,S2): Routine builder screen, presets, show-exercises toggle, persistence. Route: inline. Commit: 4be35f1, 46b416b
- T3 (S4): Phase engine (prep/work/rest/rounds) and sounds via existing SoundService/audioplayers. Route: inline. Commit: a4937de, 2143701, 8dea2fe
- T4 (S3): Workout screen with current/next exercise and 2-pose animation. Route: inline. Commit: 360f845, 5e8f14e
- T5 (S4): Background execution (screen off) via Android foreground service. Risk: item 5. Route: inline, own commit. Commit: none (blocked: needs user decision)
- T6 (S5,S6): Interstitial after selection with frequency cap, rewarded option, new AdMob units, consent gating. Risk: item 5. Route: inline, own commit. Commit: af557ed
- T7: Update Play Store data-safety declaration check, docs and help text. Route: inline. Commit: 84138c5
- T8 (S9): Audible interval beeps (own WAV assets via audioplayers, ducking music). Route: inline. Commit: ce64074
- T9 (S8): Workout screen redesign: ring, round bar, big controls, rest next-card, close confirm, info sheet. Route: inline. Commit: a84e9d1
- T10 (S8): Completion summary screen + drawn badge. Route: inline. Commit: 3238b32, dd27b19
- T11 (S8): Interval home routine cards (play + total). Route: inline. Commit: 6cefa62
- T12 (S8): Routine builder UX (fixed-size tiles with order, steppers, total). Route: inline. Commit: a7a48d5 (+ AppButton 9cb5c1b fixed empty Listo)
- T13 (S8): Exercise pictograms (16 filled figures, 11 joints, own 2-pose pair each). Route: inline. Commit: a4d4a96

## Log
- L1: "si" (approving the plan after: "podemos agregar anuncios de pantalla completa..." and "armo el plan de implementacion del modo de intervalos incluyendo estos dos formatos?")
- L2: Existing assets found: audioplayers, vibration, flutter_local_notifications, google_mobile_ads, sqflite, get_storage; no foreground-service or wakelock package yet. AdsService currently banner-only and gated by consent, first session, and Statistics visibility.
- L3: Explorer and worker subagents failed with invalid_request (not retried); T4, T6 and T7 done inline.
- L4: T5 blocked: foreground service needs a new dependency, an Android permission and a Play Console declaration; cannot be device-tested here. Decision pending from the user.
- L5: Production AdMob unit IDs for interstitial and rewarded are not set; those ads stay disabled until ADMOB_INTERSTITIAL_ANDROID and ADMOB_REWARDED_ANDROID exist in .env.production. The rewarded ad has no UI button yet.
- L6 (2026-12-11): Flutter 3.50 required Gradle 9.5.0, AGP 9.3.1, KGP 2.4.20, compilerOptions DSL, google_mobile_ads 9.3.0, vibration 3.3.0 (uncommitted, Risk item 5). Debug app installs as com.dailyfocus.app.daily_focus.debug.
- L7 (2026-12-11): Sound cues existed but were silent (no assets, tick no-op, notification-channel sounds). T8 adds 4 synthesized WAVs; 60/60 tests green. UX recording at build/ux/interval-ux.mp4. User approved mockup and order: T9 first.
- L8 (2026-12-11): Gradle 9 migration committed 07759a0 (Risk item 5). T9 verified on A12 (prep/work/rest/close-confirm screenshots); suite 67/67. Next: T10 completion screen.
- L9 (2026-12-11): "creemos un widget de tipo boton que sea primario secundario outline o texto" -> AppButton 9cb5c1b. "esa taba d piernas esta descentrada" -> pre-start summary centered 84ca038 (verified on A12). "mejora el iucono del final no se parece en nada al que te pase en la imagen" -> drawn badge dd27b19 (verified via rendered image; device check interrupted by a Google sign-in prompt on the phone, left untouched). Suite 89/89. Next: T13 pictograms.
- L10 (2026-12-11): "continua" -> T13 done; figures, completion badge and centered summary verified on A12 (work, rest, finish screenshots). Suite 90/90. All S8 tasks done; T5 still blocked.
- L11 (2026-12-11): "cangrejo , plancha con toque de hombro" -> added crab_walk and shoulder_taps with poses (library now 18, within S7 15-20).
- L12 (2026-12-11): "ondas alternas, santos en los esteps" -> added rope_waves (assumed battle-rope alternating waves) and step_jumps, with drawn equipment (ropes, step box; bench added to tricep_dips). Library now 20 = S7 upper bound; first equipment exercises (S7 said bodyweight).
