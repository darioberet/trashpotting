// Pagina pubblica di un trashpot condiviso: trashpotting.com/t/{reportId}
// (rewrite in firebase.json). Si vede senza account e dà a WhatsApp,
// Instagram & co. l'anteprima con la foto (tag og:). Mostra solo dati non
// personali: foto, tipo, quantità, luogo, indirizzo, stato e, per gli
// eventi, data e numero di partecipanti (mai i nomi). Le segnalazioni in
// approvazione o rimosse non si vedono.

const TIME_ZONE = 'Europe/Rome';
const SITE = 'https://trashpotting.com';

const T = {
  it: {
    locale: 'it-IT',
    waste: {
      'Rifiuti abbandonati': 'Rifiuti abbandonati',
      'Discarica abusiva': 'Discarica abusiva',
      'Rifiuti pericolosi': 'Rifiuti pericolosi',
    },
    wasteDefault: 'Rifiuti',
    size: { small: 'Un sacchetto', medium: 'Qualche sacco', large: 'Molti sacchi' },
    people: { small: '1 persona', medium: '2–3 persone', large: '+3 persone' },
    place: { beach: 'Spiaggia', park: 'Parco', roadside: 'Bordo strada', parking: 'Parcheggio', river: 'Lungo fiume' },
    status: {
      open: 'Da pulire',
      working: 'Pulizia in corso',
      event: 'Evento di pulizia',
      cleaned: 'Ripulita',
      gone: 'Non c\'è più',
    },
    titleOpen: (w) => `${w} da ripulire`,
    titleEvent: (when) => `Pulizia di gruppo ${when}`,
    headingEvent: 'Ripuliamo insieme!',
    titleCleaned: (w) => `${w}: ripulita!`,
    descOpen: 'Segnalata su Trashpotting. Ti va di dare una mano a ripulirla?',
    descEvent: (n) => (n === 1 ? 'C\'è già 1 iscritto.' : n > 1 ? `Ci sono già ${n} iscritti.` : 'Iscriviti anche tu.')
      + ' Porta guanti e sacchi!',
    descCleaned: 'Qualcuno l\'ha ripulita. Grazie a chi l\'ha segnalata!',
    descGone: 'Secondo la community non c\'è più.',
    eventBox: 'Evento di pulizia',
    participants: (n) => (n === 1 ? '1 iscritto' : `${n} iscritti`),
    needs: 'Per pulirla',
    ctaEvent: 'Partecipa all\'evento',
    ctaOpen: 'Aiuta a ripulirla',
    ctaOther: 'Apri nell\'app',
    maps: 'Apri in Google Maps',
    note: 'Serve un account gratuito: dopo l\'accesso arrivi direttamente qui.',
    about: 'Cos\'è Trashpotting?',
    photoAlt: 'Foto della segnalazione',
    missingTitle: 'Segnalazione non disponibile',
    missingText: 'Questa segnalazione non esiste più o non è ancora stata pubblicata.',
    missingCta: 'Scopri Trashpotting',
  },
  en: {
    locale: 'en-GB',
    waste: {
      'Rifiuti abbandonati': 'Dumped trash',
      'Discarica abusiva': 'Illegal dump',
      'Rifiuti pericolosi': 'Hazardous waste',
    },
    wasteDefault: 'Trash',
    size: { small: 'One bag', medium: 'A few bags', large: 'Lots of bags' },
    people: { small: '1 person', medium: '2–3 people', large: '3+ people' },
    place: { beach: 'Beach', park: 'Park', roadside: 'Roadside', parking: 'Parking lot', river: 'Riverside' },
    status: {
      open: 'To clean',
      working: 'Cleanup in progress',
      event: 'Cleanup event',
      cleaned: 'Cleaned up',
      gone: 'Gone',
    },
    titleOpen: (w) => `${w} to clean up`,
    titleEvent: (when) => `Group cleanup ${when}`,
    headingEvent: 'Let\'s clean up together!',
    titleCleaned: (w) => `${w}: cleaned up!`,
    descOpen: 'Reported on Trashpotting. Fancy helping clean it up?',
    descEvent: (n) => (n === 1 ? '1 person has already joined.' : n > 1 ? `${n} people have already joined.` : 'Join in.')
      + ' Bring gloves and bags!',
    descCleaned: 'Someone cleaned it up. Thanks to whoever reported it!',
    descGone: 'According to the community, it\'s gone.',
    eventBox: 'Cleanup event',
    participants: (n) => (n === 1 ? '1 person going' : `${n} people going`),
    needs: 'To clean it',
    ctaEvent: 'Join the event',
    ctaOpen: 'Help clean it up',
    ctaOther: 'Open in the app',
    maps: 'Open in Google Maps',
    note: 'You need a free account: after logging in you\'ll land right here.',
    about: 'What is Trashpotting?',
    photoAlt: 'Photo of the report',
    missingTitle: 'Report not available',
    missingText: 'This report no longer exists or hasn\'t been published yet.',
    missingCta: 'Discover Trashpotting',
  },
};

/** Fase pubblica, dagli stati salvati (vedi trashpotStatusFromString nell'app). */
function phaseOf(status) {
  switch (status) {
    case 'eventoCreato': case 'evento_creato': return 'event';
    case 'inLavorazione': case 'in_lavorazione':
    case 'puliziaInCorso': case 'pulizia_in_corso': return 'working';
    case 'ripulita': case 'pulita': return 'cleaned';
    case 'sparita': return 'gone';
    default: return 'open';
  }
}

function esc(value) {
  return String(value ?? '').replace(/[&<>"']/g, (c) => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', '\'': '&#39;',
  })[c]);
}

/** Lingua: ?lang=it|en, altrimenti italiano solo se il browser è in italiano. */
function languageOf(req) {
  const q = req.query?.lang;
  if (q === 'it' || q === 'en') return q;
  const accept = String(req.get('accept-language') || '').trim().toLowerCase();
  if (!accept) return 'it'; // anteprime (WhatsApp & co.): il pubblico è italiano
  return accept.startsWith('it') ? 'it' : 'en';
}

function formatWhen(date, t) {
  return date.toLocaleString(t.locale, {
    timeZone: TIME_ZONE, weekday: 'short', day: 'numeric', month: 'short',
    hour: '2-digit', minute: '2-digit',
  });
}

const STYLE = `
  @font-face { font-family: Figtree; font-weight: 400; font-display: swap; src: url(/assets/assets/fonts/figtree/Figtree-Regular.ttf); }
  @font-face { font-family: Figtree; font-weight: 700; font-display: swap; src: url(/assets/assets/fonts/figtree/Figtree-Bold.ttf); }
  @font-face { font-family: Figtree; font-weight: 800; font-display: swap; src: url(/assets/assets/fonts/figtree/Figtree-ExtraBold.ttf); }
  * { box-sizing: border-box; }
  body { margin: 0; background: #FAF7F0; color: #1B2521; font: 16px/1.55 Figtree, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; -webkit-font-smoothing: antialiased; }
  a { color: #0B7A5C; }
  header { background: #0E3B2E; }
  header .in { max-width: 560px; margin: 0 auto; padding: 14px 20px; display: flex; align-items: center; gap: 10px; }
  .brand { display: flex; align-items: center; gap: 10px; color: #fff; text-decoration: none; font-weight: 800; font-size: 19px; }
  .brand img { width: 34px; height: 34px; border-radius: 10px; }
  main { max-width: 560px; margin: 0 auto; padding: 20px 20px 40px; }
  .photo { width: 100%; aspect-ratio: 4 / 3; object-fit: cover; border-radius: 24px; display: block; background: #E3F2EA; }
  .chips { display: flex; flex-wrap: wrap; gap: 8px; margin: 18px 0 10px; padding: 0; list-style: none; }
  .chips li { background: #E3F2EA; color: #064E3B; border-radius: 999px; padding: 4px 12px; font-weight: 700; font-size: 14px; }
  .chips li.status { background: #FFC53D; color: #3A2A00; }
  .chips li.status.done { background: #0B7A5C; color: #fff; }
  h1 { font-size: 28px; line-height: 1.15; letter-spacing: -.5px; margin: 0 0 6px; font-weight: 800; }
  .addr { color: #55625C; margin: 0 0 18px; }
  .desc { margin: 0 0 18px; }
  .box { background: #fff; border: 1px solid #DCE8E1; border-radius: 20px; padding: 16px 18px; margin: 0 0 14px; }
  .box b { display: block; font-size: 13px; letter-spacing: 1px; text-transform: uppercase; color: #0B7A5C; margin-bottom: 4px; }
  .box .big { font-size: 19px; font-weight: 800; }
  .box .muted { color: #55625C; }
  .btn { display: flex; align-items: center; justify-content: center; min-height: 54px; padding: 12px 22px; border-radius: 16px; font: 800 17px/1.2 Figtree, system-ui, sans-serif; text-decoration: none; margin-top: 12px; }
  .btn-yellow { background: #FFC53D; color: #3A2A00; box-shadow: 0 5px 0 #D99A0A; }
  .btn-line { border: 2px solid #DCE8E1; color: #064E3B; background: #fff; }
  .note { color: #55625C; font-size: 14px; text-align: center; margin: 14px 0 0; }
  .about { display: block; text-align: center; margin-top: 22px; font-weight: 700; }
`;

function page({ lang, title, description, image, url, body, status = 200 }) {
  const html = `<!DOCTYPE html>
<html lang="${lang}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)} · Trashpotting</title>
<meta name="description" content="${esc(description)}">
<meta name="theme-color" content="#0E3B2E">
<meta property="og:site_name" content="Trashpotting">
<meta property="og:type" content="website">
<meta property="og:title" content="${esc(title)}">
<meta property="og:description" content="${esc(description)}">
<meta property="og:image" content="${esc(image)}">
<meta property="og:url" content="${esc(url)}">
<meta name="twitter:card" content="${image.includes('Icon-512') ? 'summary' : 'summary_large_image'}">
<link rel="icon" type="image/png" href="/favicon.png">
<style>${STYLE}</style>
</head>
<body>
<header><div class="in"><a class="brand" href="/scopri?lang=${lang}"><img src="/icons/Icon-192.png" alt="">Trashpotting</a></div></header>
<main>
${body}
</main>
</body>
</html>`;
  return { status, html };
}

/** HTML della pagina per [reportId]; [snap] è il documento Firestore. */
function renderSharePage(reportId, snap, req) {
  const lang = languageOf(req);
  const t = T[lang];
  const url = `${SITE}/t/${encodeURIComponent(reportId)}`;
  const fallbackImage = `${SITE}/icons/Icon-512.png`;
  const data = snap.exists ? snap.data() : null;

  if (!data || data.approval === 'pending') {
    return page({
      lang, title: t.missingTitle, description: t.missingText, image: fallbackImage, url, status: 404,
      body: `<h1>${esc(t.missingTitle)}</h1>
<p class="desc">${esc(t.missingText)}</p>
<a class="btn btn-yellow" href="/scopri?lang=${lang}">${esc(t.missingCta)}</a>`,
    });
  }

  const phase = phaseOf(data.status);
  const rawType = data.typeLabel || data.type || '';
  const waste = t.waste[rawType] || rawType || t.wasteDefault;
  const eventAt = data.event?.scheduledAt?.toDate?.();
  const participants = Array.isArray(data.event?.participants) ? data.event.participants.length : 0;
  const when = eventAt ? formatWhen(eventAt, t) : '';

  let title;
  let description;
  if (phase === 'event' && eventAt) {
    title = t.titleEvent(when);
    description = `${waste} · ${data.address || ''}. ${t.descEvent(participants)}`;
  } else if (phase === 'cleaned') {
    title = t.titleCleaned(waste);
    description = t.descCleaned;
  } else if (phase === 'gone') {
    title = waste;
    description = t.descGone;
  } else {
    title = t.titleOpen(waste);
    description = t.descOpen;
  }

  const photo = (phase === 'cleaned' && data.cleanupPhotoUrl) || data.photoUrl || null;
  const chips = [
    `<li class="status${phase === 'cleaned' ? ' done' : ''}">${esc(t.status[phase])}</li>`,
    `<li>${esc(waste)}</li>`,
    data.place && t.place[data.place] ? `<li>${esc(t.place[data.place])}</li>` : '',
  ].join('');

  const appLink = `/#/app/report/${encodeURIComponent(reportId)}`;
  const cta = phase === 'event' ? t.ctaEvent : phase === 'open' ? t.ctaOpen : t.ctaOther;
  const lat = data.latitude;
  const lng = data.longitude;
  const maps = typeof lat === 'number' && typeof lng === 'number'
    ? `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`
    : null;

  const eventBox = phase === 'event' && eventAt
    ? `<div class="box"><b>${esc(t.eventBox)}</b><div class="big">${esc(when)}</div>`
      + `<div class="muted">${esc(t.participants(participants))}</div></div>`
    : '';
  const sizeBox = phase !== 'cleaned' && phase !== 'gone' && t.size[data.size]
    ? `<div class="box"><b>${esc(t.needs)}</b><div class="big">${esc(t.size[data.size])}</div>`
      + `<div class="muted">${esc(t.people[data.size])}</div></div>`
    : '';

  return page({
    lang, title, description, image: photo || fallbackImage, url,
    body: `${photo ? `<img class="photo" src="${esc(photo)}" alt="${esc(t.photoAlt)}">` : ''}
<ul class="chips">${chips}</ul>
<h1>${esc(phase === 'event' && eventAt ? t.headingEvent : title)}</h1>
${data.address ? `<p class="addr">${esc(data.address)}</p>` : ''}
<p class="desc">${esc(phase === 'event' ? t.descEvent(participants) : description)}</p>
${eventBox}
${sizeBox}
<a class="btn btn-yellow" href="${appLink}">${esc(cta)}</a>
${maps ? `<a class="btn btn-line" href="${maps}" target="_blank" rel="noopener">${esc(t.maps)}</a>` : ''}
<p class="note">${esc(t.note)}</p>
<a class="about" href="/scopri?lang=${lang}">${esc(t.about)}</a>`,
  });
}

module.exports = { renderSharePage, phaseOf, languageOf };
