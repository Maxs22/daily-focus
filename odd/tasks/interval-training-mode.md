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

## Tasks
- T1 (S1,S2,S7): Exercise + routine models and built-in library, tests first. Route: inline. Commit: c8f8f25
- T2 (S1,S2): Routine builder screen, presets, show-exercises toggle, persistence. Route: inline. Commit: 4be35f1, 46b416b
- T3 (S4): Phase engine (prep/work/rest/rounds) and sounds via existing SoundService/audioplayers. Route: inline. Commit: a4937de, 2143701, 8dea2fe
- T4 (S3): Workout screen with current/next exercise and 2-pose animation. Route: inline. Commit: 360f845, 5e8f14e
- T5 (S4): Background execution (screen off) via Android foreground service. Risk: item 5. Route: inline, own commit. Commit: none (blocked: needs user decision)
- T6 (S5,S6): Interstitial after selection with frequency cap, rewarded option, new AdMob units, consent gating. Risk: item 5. Route: inline, own commit. Commit: af557ed
- T7: Update Play Store data-safety declaration check, docs and help text. Route: inline. Commit: 84138c5

## Log
- L1: "si" (approving the plan after: "podemos agregar anuncios de pantalla completa..." and "armo el plan de implementacion del modo de intervalos incluyendo estos dos formatos?")
- L2: Existing assets found: audioplayers, vibration, flutter_local_notifications, google_mobile_ads, sqflite, get_storage; no foreground-service or wakelock package yet. AdsService currently banner-only and gated by consent, first session, and Statistics visibility.
- L3: Explorer and worker subagents failed with invalid_request (not retried); T4, T6 and T7 done inline.
- L4: T5 blocked: foreground service needs a new dependency, an Android permission and a Play Console declaration; cannot be device-tested here. Decision pending from the user.
- L5: Production AdMob unit IDs for interstitial and rewarded are not set; those ads stay disabled until ADMOB_INTERSTITIAL_ANDROID and ADMOB_REWARDED_ANDROID exist in .env.production. The rewarded ad has no UI button yet.
