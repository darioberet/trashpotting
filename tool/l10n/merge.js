// Unisce i blocchi di traduzione tool/l10n/parts/<area>.<lingua>.json in
// lib/l10n/app_<lingua>.arb, poi va lanciato `flutter gen-l10n`.
//   node tool/l10n/merge.js
// Le chiavi devono essere uniche tra i blocchi e presenti in entrambe le
// lingue (le voci "@chiave" con i segnaposto stanno nel file .it).
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..', '..');
const partsDir = path.join(__dirname, 'parts');
const langs = ['it', 'en'];
const merged = Object.fromEntries(langs.map((l) => [l, { '@@locale': l }]));
const owner = {};
let errors = 0;

const files = fs.readdirSync(partsDir).filter((f) => f.endsWith('.json')).sort();
for (const file of files) {
  const m = file.match(/^(.+)\.(it|en)\.json$/);
  if (!m) continue;
  const [, area, lang] = m;
  const data = JSON.parse(fs.readFileSync(path.join(partsDir, file), 'utf8'));
  for (const [key, value] of Object.entries(data)) {
    const id = `${lang}:${key}`;
    if (owner[id]) {
      console.error(`Chiave doppia "${key}" (${lang}) in ${area} e ${owner[id]}`);
      errors++;
    }
    owner[id] = area;
    // I metadati (@chiave) servono solo nel modello italiano.
    if (key.startsWith('@') && lang !== 'it') continue;
    merged[lang][key] = value;
  }
}

const keys = (l) => Object.keys(merged[l]).filter((k) => !k.startsWith('@'));
for (const k of keys('it')) {
  if (!(k in merged.en)) { console.error(`Manca in inglese: ${k} (${owner['it:' + k]})`); errors++; }
}
for (const k of keys('en')) {
  if (!(k in merged.it)) { console.error(`Manca in italiano: ${k} (${owner['en:' + k]})`); errors++; }
}

for (const l of langs) {
  fs.writeFileSync(
    path.join(root, 'lib', 'l10n', `app_${l}.arb`),
    JSON.stringify(merged[l], null, 2) + '\n',
  );
}
console.log(`${keys('it').length} testi, ${files.length} file${errors ? `, ${errors} errori` : ''}`);
process.exit(errors ? 1 : 0);
