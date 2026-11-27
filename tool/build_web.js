// Compila l'app web e prepara il sito per Firebase Hosting: l'app sta nella
// radice (https://trashpotting.com/), accanto alle pagine legali.
//
//   node tool/build_web.js
//   (con notifiche: WEB_PUSH_VAPID_KEY=... node tool/build_web.js)
//
// Poi: firebase deploy --only hosting
//
// Risultato in build/site (non versionato):
//   build/web/*  → l'app Flutter (index.html, main.dart.js, icone, …) e il
//                  service worker delle notifiche (web/firebase-messaging-sw.js)
//   hosting/*    → pagine legali (privacy, termini, eliminazione-account,
//                  legale), immagini delle email
const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..');
const site = path.join(root, 'build', 'site');
const pages = path.join(root, 'hosting');

const vapid = process.env.WEB_PUSH_VAPID_KEY ?? '';
const defines = vapid ? ` --dart-define=WEB_PUSH_VAPID_KEY=${vapid}` : '';
if (!vapid) console.log('WEB_PUSH_VAPID_KEY non impostata: notifiche web spente.');

execSync(`flutter build web --release --base-href /${defines}`, {
  cwd: root,
  stdio: 'inherit',
  shell: true,
});

fs.rmSync(site, { recursive: true, force: true });
fs.cpSync(path.join(root, 'build', 'web'), site, { recursive: true });
for (const name of fs.readdirSync(pages)) {
  const target = path.join(site, name);
  if (fs.existsSync(target)) {
    throw new Error(`hosting/${name} coincide con un file dell'app web.`);
  }
  fs.cpSync(path.join(pages, name), target, { recursive: true });
}
console.log('Pronto in build/site. Pubblica con: firebase deploy --only hosting');
