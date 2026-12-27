# Watch alerts for interval phases
Branch: feature/watch-phase-alerts (from develop). Target user device: Samsung Galaxy Fit3 (notification mirroring only).

## Specs
- S1: "que el intervalo suene en una smartwatch" / "tiene un Samsung Galaxy fit3" / "dale, armalo para la próxima versión" (2026-12-24). Check: with the option on, the phone posts one notification per phase change, also with the screen off, and the app stays in step on return.

## Tasks
- T1 (S1): Phase alert schedule, scheduler, toggle and engine wall-clock catch-up, tests first. Route: inline. No new dependency, permission or foreground service (supersedes T5 approach of interval-training-mode). Risk: item 4 (timers). Commit: none.
- S2: "la pantalla tiene que detectar si hay un reloj vinculado si no no muestra el mensaje" (2026-12-24). Check: no wearable companion app with notification access -> switch hidden, nothing scheduled.

## Log
- T1 + S2: implemented; `fvm flutter test` 109/109, analyze clean. A12: phase notification posted with the screen off (channel interval_phases, id 2002). Not verified: a real Fit3.
- S3: "hay que arreglar los logos que no se ven bien en las notis ni cuando entras no hay contraste". Own status bar icon (ic_stat_focus + res/raw/keep.xml) and white rim on the adaptive icon. Verified: app info icon on the A12; 109/109 tests. Not verified: notification icon and launch screen on the A56, release build.
- Fit3 on A56 received the alerts but did not forward them: "show while using phone" off and screen on. Pending: confirm vibration locked, then add that hint under the switch.
- 2026-12-24: user confirmed the Fit3 vibrates when the alerts arrive. Added the setup hint under the switch.
- S4: Start/Reset hidden behind the bottom bar on the A56 (user: continue, 2026-12-24). Daily goal card moved below the timer controls.
- S5: "cuando termina la rutina tiene que salir si o si el banner por mas que la pantlla este apagada cuando vuelve tiene que salir". Completion interstitial skips the gap and first-session rules, waits for resume and up to 5 s for the load. Ads disabled or no consent still block it.
- 2026-12-24: on the A12, after a full routine with the screen off, the user reported the ad on unlock.
- 2026-12-26: 2.0.0+15 crashed on launch (R8 removed the WorkDatabase constructor). Fixed with a keep rule, verified with a side-by-side release APK on the A12. Always launch a release build before publishing.
