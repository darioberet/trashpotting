# Versione web

Stesso codice dell'app Android (`flutter build web`, output in `build/web`).

## Già fatto nel codice
- Foto: compresse e caricate come byte (`putData`), anteprime con
  `localPhotoProvider` (`widgets/local_photo.dart`): funzionano anche nel
  browser, dove il "percorso" della foto è un indirizzo `blob:`.
- Schermi larghi: l'app sta in una colonna da 480 px (`widgets/phone_frame.dart`).
- Posizione: sul web non c'è il blocco "posizione obbligatoria"; la mappa la
  chiede al browser (serve HTTPS) e, se rifiutata, parte dal centro Italia.
- Crashlytics è già escluso sul web (`main.dart`).
- Installabile (PWA): `web/manifest.json` e icone in `web/icons` (generate da
  `assets/icon/icon.png`). L'invito a installare è uno script in
  `web/index.html` (`window.trashpottingInstall`), letto da
  `services/install_prompt.dart`: su Chrome Android apre la finestra del
  browser, su iPhone e altri browser mostra i passi a mano. Compare come
  striscia sopra la barra in basso (`widgets/install_banner.dart`, la X la
  nasconde per sempre) e come voce nel Profilo.

## Da configurare (una volta, dalle console)
1. **Foto visibili nel browser (CORS di Storage).** Flutter web scarica le
   immagini con richieste che lo Storage deve autorizzare:
   `gcloud storage buckets update gs://trashpotting-app.firebasestorage.app --cors-file=storage-cors.json`
   (oppure `gsutil cors set storage-cors.json gs://trashpotting-app.firebasestorage.app`).
   Se il sito avrà un dominio diverso, aggiungerlo in `storage-cors.json`.
2. **Google Maps.** La mappa usa la "Browser key" di Firebase (progetto
   `trashpotting-app`, la stessa di `firebase_options.dart`): in Google Cloud
   Console → Credenziali ha la "Maps JavaScript API" tra le API consentite e i
   referrer `trashpotting.com`, `www.trashpotting.com`, `trashpotting-app.web.app`, `trashpotting-app.firebaseapp.com`,
   `localhost:5000` (prove in locale).
3. **Firebase Auth.** Il dominio del sito va in Authentication →
   Impostazioni → Domini autorizzati (`trashpotting.com` e quelli `web.app`/`firebaseapp.com` ci
   sono già).

## Pubblicazione
L'app web sta nella radice del sito (`https://trashpotting.com/`, anche
`https://trashpotting-app.web.app/`), accanto alle pagine legali
(`/privacy`, `/termini`, `/eliminazione-account`, indice in `/legale`;
sorgenti in `hosting/`). Il vecchio indirizzo `/app/` reindirizza a `/`
(`firebase.json`); il link resta nel Login ("Privacy · Termini d'uso").
1. `node tool/build_web.js` (con le notifiche:
   `WEB_PUSH_VAPID_KEY=... node tool/build_web.js`): compila con base `/` e
   assembla il sito in `build/site` (app + contenuto di `hosting/`). Il
   service worker delle notifiche arriva da `web/`. Non versionato.
2. `firebase deploy --only hosting`: pubblica `build/site`. Senza il passo 1
   il deploy fallisce (cartella mancante) o ripubblica la build precedente.

## Notifiche push sul web (rimandate)
**Decisione:** per ora niente notifiche sul web. Si compila senza
`WEB_PUSH_VAPID_KEY`, quindi restano spente; il codice resta pronto per quando
si vorranno attivare.

- Codice pronto: `PushService` registra il browser (piattaforma `web`) se la
  build ha la chiave VAPID; il service worker è `web/firebase-messaging-sw.js`;
  le Cloud Functions aggiungono il link che apre la segnalazione.
- Da fare: creare la chiave in Console Firebase → Impostazioni progetto →
  Cloud Messaging → Certificati push web, e ripubblicare le functions.
- Su iPhone funzionano solo se il sito è aggiunto alla schermata Home.

## Ancora da fare
- App Check sul web: reCAPTCHA Enterprise (insieme ad App Check Android).
