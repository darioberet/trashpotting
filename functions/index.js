// Notifiche push di Trashpotting.
//
// Ogni notifica viene anche salvata in users/{uid}/notifications, così compare
// nella schermata Notifiche dell'app; poi viene inviata via FCM a tutti i
// dispositivi dell'utente (users/{uid}/devices/{token}).
//
//   1. Segnalazione ripulita     → all'autore
//   2. Promemoria evento          → ai partecipanti, il giorno prima
//   3. Nuova segnalazione vicina  → a chi è entro 5 km (max 1 al giorno),
//                                    quando un admin la approva
//   4. Segnalazione da approvare  → agli admin
//   5. Esito dell'approvazione    → all'autore
//
// Ruoli (users/{uid}.role: 'admin' | 'superadmin') e registro delle azioni
// degli admin (adminLog), vedi la sezione "Ruoli e registro".
//
// Assegna anche i punti in classifica (vedi POINTS): l'app non può più
// modificarli, quindi non si possono gonfiare scrivendo su Firestore.

const { randomUUID, createHash } = require('crypto');
const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getStorage } = require('firebase-admin/storage');
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { onDocumentUpdated, onDocumentCreated } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const { onCall, onRequest, HttpsError } = require('firebase-functions/v2/https');
const { setGlobalOptions, logger } = require('firebase-functions/v2');
const { geohashQueryBounds, distanceBetween } = require('geofire-common');
const { renderSharePage } = require('./share_page');
const { buildEmail } = require('./emails');
const { defineSecret } = require('firebase-functions/params');

initializeApp();
const db = getFirestore();

// Vicino al database (eur3) e agli utenti; 1 istanza basta e limita i costi.
setGlobalOptions({ region: 'europe-west1', maxInstances: 3 });

const NEARBY_RADIUS_KM = 5;
const NEARBY_MIN_INTERVAL_MS = 24 * 60 * 60 * 1000;
const TIME_ZONE = 'Europe/Rome';
// App web (Firebase Hosting, sottocartella /app): il tocco su una notifica
// web apre la segnalazione. Indirizzi con # (strategia predefinita di Flutter).
const WEB_APP_URL = 'https://trashpotting.com/';

async function usernameOf(uid) {
  if (!uid) return null;
  const snap = await db.doc(`users/${uid}`).get();
  const name = snap.get('username');
  return typeof name === 'string' && name.trim() ? name.trim() : null;
}

// ── Punti in classifica ────────────────────────────────────────────────────
// Stessi valori di pointsPerReport/pointsPerCleanup/pointsPerVote nell'app,
// che li usa solo nei testi.
const POINTS = { report: 1, cleanup: 2, vote: 1 };

/**
 * Aggiunge [amount] punti a [uid], una sola volta per [key]: la chiave è
 * registrata in pointsLedger nella stessa transazione, così un trigger
 * eseguito due volte (Firestore li consegna "almeno una volta") non conta
 * doppio e una segnalazione ripristinata non ripaga la pulizia.
 */
async function awardPoints(uid, key, amount) {
  if (!uid) return;
  const ledgerRef = db.doc(`pointsLedger/${key}`);
  const boardRef = db.doc(`leaderboard/${uid}`);
  const userRef = db.doc(`users/${uid}`);
  await db.runTransaction(async (tx) => {
    const [ledger, board, user] = await Promise.all([
      tx.get(ledgerRef), tx.get(boardRef), tx.get(userRef),
    ]);
    if (ledger.exists) return;
    const name = user.get('username');
    const username = typeof name === 'string' && name.trim()
      ? name.trim()
      : (board.get('username') ?? 'Utente');
    tx.set(ledgerRef, { uid, amount, createdAt: FieldValue.serverTimestamp() });
    tx.set(boardRef, { username, points: FieldValue.increment(amount) }, { merge: true });
  });
  logger.info(`+${amount} punti a ${uid} (${key})`);
}

// Nuove segnalazioni (`approval: 'pending'`) finché un admin non le approva.
const isPending = (report) => report?.approval === 'pending';
// Blocco di reviewReport durante l'approvazione; scaduto, si può riprovare.
const REVIEW_LOCK_MS = 2 * 60 * 1000;

// Il punto della segnalazione arriva all'approvazione (onReportApproved);
// qui solo per quelle create senza approvazione (prima di questa funzione).
exports.pointsOnReportCreated = onDocumentCreated('reports/{reportId}', (event) => {
  const report = event.data.data();
  if (isPending(report)) return null;
  return awardPoints(report.uid, `report_${event.params.reportId}`, POINTS.report);
});

exports.pointsOnReportCleaned = onDocumentUpdated('reports/{reportId}', (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (before.status === 'ripulita' || after.status !== 'ripulita') return null;
  return awardPoints(after.cleaningOwner?.uid, `cleanup_${event.params.reportId}`, POINTS.cleanup);
});

exports.pointsOnVote = onDocumentCreated('reports/{reportId}/votes/{uid}', (event) =>
  awardPoints(event.params.uid, `vote_${event.params.reportId}_${event.params.uid}`, POINTS.vote));

// ── Testi delle notifiche, in italiano e inglese ───────────────────────────
// La lingua è quella scelta nell'app (users/{uid}/notifyPrefs/settings.lang,
// la salva l'app); senza, italiano.
const MESSAGES = {
  it: {
    yourReport: 'la tua segnalazione',
    aVolunteer: 'un volontario',
    report_cleaned: ({ what, cleaner }) => ({
      title: '🎉 Zona ripulita!',
      body: `${what} è stata ripulita da ${cleaner}. Grazie per averla segnalata!`,
    }),
    event_reminder: ({ when, address }) => ({
      title: '📅 Domani si pulisce!',
      body: `Domani alle ${when} c'è la pulizia${address ? ` in ${address}` : ''}. Porta guanti e sacchi!`,
    }),
    nearby_report: ({ km, what }) => ({
      title: '📍 Nuova segnalazione vicino a te',
      body: `${km < 1 ? `A ${Math.round(km * 1000)} m` : `A ${km.toFixed(1).replace('.', ',')} km`} da te: ${what}. Ti va di dare un'occhiata?`,
    }),
    report_pending: ({ what }) => ({
      title: 'Nuova segnalazione da approvare',
      body: `${what}: controlla la foto e approvala o rifiutala.`,
    }),
    report_rejected: ({ what, note }) => ({
      title: 'Segnalazione non approvata',
      body: note
        ? `${what} non è stata pubblicata: ${note}`
        : `${what} non è stata pubblicata. Controlla che la foto mostri bene i rifiuti e riprova.`,
    }),
    report_approved: ({ what, points }) => ({
      title: 'Segnalazione pubblicata',
      body: `${what} è stata approvata ed è visibile a tutti. Hai guadagnato ${points} ${points === 1 ? 'punto' : 'punti'}!`,
    }),
  },
  en: {
    yourReport: 'your report',
    aVolunteer: 'a volunteer',
    report_cleaned: ({ what, cleaner }) => ({
      title: '🎉 Area cleaned up!',
      body: `${capitalize(what)} was cleaned up by ${cleaner}. Thanks for reporting it!`,
    }),
    event_reminder: ({ when, address }) => ({
      title: '📅 Cleanup tomorrow!',
      body: `Tomorrow at ${when} there's a cleanup${address ? ` at ${address}` : ''}. Bring gloves and bags!`,
    }),
    nearby_report: ({ km, what }) => ({
      title: '📍 New report near you',
      body: `${km < 1 ? `${Math.round(km * 1000)} m` : `${km.toFixed(1)} km`} from you: ${what}. Fancy a look?`,
    }),
    report_pending: ({ what }) => ({
      title: 'New report to approve',
      body: `${capitalize(what)}: check the photo and approve or reject it.`,
    }),
    report_rejected: ({ what, note }) => ({
      title: 'Report not approved',
      body: note
        ? `${capitalize(what)} wasn't published: ${note}`
        : `${capitalize(what)} wasn't published. Make sure the photo clearly shows the trash and try again.`,
    }),
    report_approved: ({ what, points }) => ({
      title: 'Report published',
      body: `${capitalize(what)} was approved and is now visible to everyone. You earned ${points} ${points === 1 ? 'point' : 'points'}!`,
    }),
  },
};

function capitalize(text) {
  return text.charAt(0).toUpperCase() + text.slice(1);
}

async function languageOf(uid) {
  const snap = await db.doc(`users/${uid}/notifyPrefs/settings`).get();
  return snap.get('lang') === 'en' ? 'en' : 'it';
}

/**
 * Salva la notifica nell'app e la invia ai dispositivi di [uid], nella sua
 * lingua: [params] sono i dati per il testo di MESSAGES[lingua][type] (con
 * [report] il titolo breve "«nota»" / "la tua segnalazione" è in `what`).
 * I token non più validi vengono rimossi.
 */
async function notify(uid, { type, reportId, report, params = {} }) {
  const lang = await languageOf(uid);
  const t = MESSAGES[lang];
  const { title, body } = t[type]({
    ...params,
    ...(report ? { what: shortTitle(report, lang) } : {}),
    ...(params.cleaner === null ? { cleaner: t.aVolunteer } : {}),
  });
  await db.collection(`users/${uid}/notifications`).add({
    type,
    title,
    body,
    reportId: reportId ?? null,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  });

  const devices = await db.collection(`users/${uid}/devices`).get();
  if (devices.empty) return;
  const tokens = devices.docs.map((d) => d.id);

  const res = await getMessaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: { type, ...(reportId ? { reportId } : {}) },
    webpush: {
      // Senza Urgency alta Android può ritardare la consegna a telefono fermo.
      headers: { Urgency: 'high' },
      notification: { icon: `${WEB_APP_URL}icons/Icon-192.png` },
      ...(reportId ? { fcmOptions: { link: `${WEB_APP_URL}#/app/report/${reportId}` } } : {}),
    },
    android: {
      priority: 'high',
      notification: { channelId: 'trashpotting_default', icon: 'ic_notification', color: '#0B7A5C' },
    },
  });

  if (res.failureCount > 0) {
    logger.warn('notify: invii non riusciti', {
      uid,
      type,
      errors: res.responses
        .map((r, i) => (r.error ? `${tokens[i].slice(0, 12)}…: ${r.error.code}` : null))
        .filter(Boolean),
    });
  }

  const stale = [];
  res.responses.forEach((r, i) => {
    const code = r.error?.code;
    if (code === 'messaging/registration-token-not-registered' ||
        code === 'messaging/invalid-registration-token') {
      stale.push(devices.docs[i].ref.delete());
    }
  });
  await Promise.all(stale);
}

function shortTitle(report, lang = 'it') {
  const note = (report.note ?? '').trim();
  if (!note) return MESSAGES[lang].yourReport;
  return note.length > 40 ? `«${note.slice(0, 40)}…»` : `«${note}»`;
}

// ── 1. Segnalazione ripulita → autore ──────────────────────────────────────
exports.onReportCleaned = onDocumentUpdated('reports/{reportId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (before.status === 'ripulita' || after.status !== 'ripulita') return;

  const author = after.uid;
  const cleaner = after.cleaningOwner?.uid;
  if (!author || author === cleaner) return;

  const cleanerName = after.cleaningOwner?.username || (await usernameOf(cleaner)) || null;
  await notify(author, {
    type: 'report_cleaned',
    report: after,
    params: { cleaner: cleanerName },
    reportId: event.params.reportId,
  });
});

// ── 2. Promemoria evento → partecipanti, il giorno prima ───────────────────
// Scarto di Roma da UTC in un certo istante (es. +2h in estate), letto da
// Intl: non dipende dal fuso orario del server.
function romeOffsetMs(date) {
  const name = new Intl.DateTimeFormat('en-US', { timeZone: TIME_ZONE, timeZoneName: 'shortOffset' })
    .formatToParts(date).find((p) => p.type === 'timeZoneName').value; // "GMT+2"
  const m = name.match(/GMT([+-]\d+)(?::(\d+))?/);
  if (!m) return 0;
  const sign = m[1].startsWith('-') ? -1 : 1;
  return (Number(m[1]) * 60 + sign * Number(m[2] ?? 0)) * 60 * 1000;
}

/** [inizio, fine) del giorno di Roma a [daysFromToday] giorni da oggi, in UTC. */
function romeDayBounds(daysFromToday) {
  const ymd = new Intl.DateTimeFormat('en-CA', {
    timeZone: TIME_ZONE, year: 'numeric', month: '2-digit', day: '2-digit',
  }).format(new Date()); // YYYY-MM-DD
  const [y, mo, d] = ymd.split('-').map(Number);
  const midnight = (offsetDays) => {
    const guess = new Date(Date.UTC(y, mo - 1, d + offsetDays));
    return new Date(guess.getTime() - romeOffsetMs(guess));
  };
  return [midnight(daysFromToday), midnight(daysFromToday + 1)];
}

exports.eventReminders = onSchedule(
  { schedule: 'every day 18:00', timeZone: TIME_ZONE },
  async () => {
    const [start, end] = romeDayBounds(1);
    const snap = await db.collection('reports')
      .where('event.scheduledAt', '>=', Timestamp.fromDate(start))
      .where('event.scheduledAt', '<', Timestamp.fromDate(end))
      .get();

    for (const doc of snap.docs) {
      const report = doc.data();
      if (report.status !== 'eventoCreato') continue;
      const when = report.event.scheduledAt.toDate().toLocaleTimeString('it-IT', {
        timeZone: TIME_ZONE, hour: '2-digit', minute: '2-digit',
      });
      const uids = [...new Set((report.event.participants ?? []).map((p) => p.uid).filter(Boolean))];
      await Promise.all(uids.map((uid) => notify(uid, {
        type: 'event_reminder',
        params: { when, address: report.address || null },
        reportId: doc.id,
      })));
    }
    logger.info(`Promemoria inviati per ${snap.size} eventi`);
  },
);

// ── 3. Nuova segnalazione vicina → utenti entro 5 km, max 1 al giorno ──────
async function notifyNearby(reportId, report) {
  const { latitude, longitude, uid: author } = report;
  if (typeof latitude !== 'number' || typeof longitude !== 'number') return;

  const center = [latitude, longitude];
  const bounds = geohashQueryBounds(center, NEARBY_RADIUS_KM * 1000);
  const snaps = await Promise.all(bounds.map(([s, e]) =>
    db.collectionGroup('notifyPrefs')
      .where('nearby', '==', true)
      .orderBy('geohash')
      .startAt(s)
      .endAt(e)
      .limit(500)
      .get()));

  const now = Date.now();
  const seen = new Set();
  const jobs = [];
  for (const doc of snaps.flatMap((s) => s.docs)) {
    const uid = doc.ref.parent.parent.id;
    if (uid === author || seen.has(uid)) continue;
    seen.add(uid);
    const p = doc.data();
    if (typeof p.latitude !== 'number' || typeof p.longitude !== 'number') continue;
    const km = distanceBetween([p.latitude, p.longitude], center);
    if (km > NEARBY_RADIUS_KM) continue;
    const last = p.lastNearbyAt?.toMillis?.() ?? 0;
    if (now - last < NEARBY_MIN_INTERVAL_MS) continue;

    jobs.push(doc.ref.update({ lastNearbyAt: FieldValue.serverTimestamp() })
      .then(() => notify(uid, {
        type: 'nearby_report',
        report,
        params: { km },
        reportId,
      })));
  }
  await Promise.all(jobs);
  logger.info(`Segnalazione ${reportId}: notificati ${jobs.length} utenti vicini`);
}

exports.onReportCreated = onDocumentCreated('reports/{reportId}', async (event) => {
  const report = event.data.data();
  const reportId = event.params.reportId;
  if (isPending(report)) {
    const admins = await adminUids();
    await Promise.all(admins.filter((uid) => uid !== report.uid).map((uid) => notify(uid, {
      type: 'report_pending',
      report,
      reportId,
    })));
    return;
  }
  await notifyNearby(reportId, report);
});

// ── 4-5. Approvazione delle nuove segnalazioni ─────────────────────────────
// Admin = users/{uid}.role 'admin' o 'superadmin'. Elenco in memoria per
// 5 minuti.
const ADMIN_ROLES = ['admin', 'superadmin'];
let adminCache = { at: 0, uids: [] };
async function adminUids() {
  if (Date.now() - adminCache.at < 5 * 60 * 1000) return adminCache.uids;
  const snap = await db.collection('users').where('role', 'in', ADMIN_ROLES).get();
  const uids = snap.docs.map((d) => d.id);
  adminCache = { at: Date.now(), uids };
  return uids;
}

async function roleOf(uid) {
  if (!uid) return null;
  const role = (await db.doc(`users/${uid}`).get()).get('role');
  return ADMIN_ROLES.includes(role) ? role : null;
}

/** Ruolo di chi chiama; errore se non è admin. */
async function requireAdmin(request) {
  const role = await roleOf(request.auth?.uid);
  if (!role) throw new HttpsError('permission-denied', 'Solo gli admin.');
  return role;
}

/**
 * Sposta la foto da pending_photos/ a report_photos/ (leggibile da tutti gli
 * utenti) e restituisce il link pubblico, nello stesso formato di quelli
 * creati dall'app con getDownloadURL.
 */
async function publishPendingPhoto(path, uid) {
  const bucket = getStorage().bucket();
  const name = path.split('/').pop();
  const dest = bucket.file(`report_photos/${uid}/${name}`);
  const token = randomUUID();
  // Le opzioni di copy() sono il corpo della richiesta "rewrite" (una
  // risorsa Object): `metadata` è già quello personalizzato. Annidarlo
  // un'altra volta perdeva il token e il link restituito non funzionava.
  await bucket.file(path).copy(dest, {
    contentType: 'image/jpeg',
    metadata: { firebaseStorageDownloadTokens: token },
  });
  await bucket.file(path).delete({ ignoreNotFound: true });
  return `https://firebasestorage.googleapis.com/v0/b/${bucket.name}/o/${encodeURIComponent(dest.name)}?alt=media&token=${token}`;
}

// Chiamata dal pannello admin: { reportId, approve: bool, reason?: string }.
exports.reviewReport = onCall(async (request) => {
  await requireAdmin(request);
  const { reportId, approve, reason } = request.data ?? {};
  if (typeof reportId !== 'string' || typeof approve !== 'boolean') {
    throw new HttpsError('invalid-argument', 'reportId e approve sono obbligatori.');
  }
  const ref = db.doc(`reports/${reportId}`);
  const note = typeof reason === 'string' ? reason.trim().slice(0, 300) : '';

  // Una sola richiesta per segnalazione: due chiamate quasi insieme (doppio
  // tocco, due admin) leggevano entrambe "pending" e mandavano due notifiche.
  // La transazione prende in carico la segnalazione: approvando mette un
  // blocco (la foto si copia fuori dalla transazione), rifiutando la sposta
  // subito in removedReports.
  const report = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) throw new HttpsError('not-found', 'Segnalazione non trovata.');
    const data = snap.data();
    const lockedAt = data.reviewLock?.toMillis?.() ?? 0;
    if (!isPending(data) || Date.now() - lockedAt < REVIEW_LOCK_MS) {
      throw new HttpsError('failed-precondition', 'La segnalazione è già stata valutata.');
    }
    if (approve) {
      tx.update(ref, { reviewLock: Timestamp.now() });
    } else {
      // Rifiutata: resta traccia in removedReports (come le rimozioni dalla
      // moderazione), la foto si cancella dopo.
      const { reviewLock: _lock, ...rest } = data;
      tx.set(db.doc(`removedReports/${reportId}`), {
        ...rest,
        rejected: true,
        reason: note || null,
        removedAt: FieldValue.serverTimestamp(),
        removedBy: request.auth.uid,
      });
      tx.delete(ref);
    }
    return data;
  });

  if (approve) {
    try {
      const photoUrl = report.photoPath
        ? await publishPendingPhoto(report.photoPath, report.uid)
        : null;
      await ref.update({
        approval: 'approved',
        photoUrl,
        photoPath: FieldValue.delete(),
        reviewLock: FieldValue.delete(),
        approvedAt: FieldValue.serverTimestamp(),
        approvedBy: request.auth.uid,
      });
    } catch (e) {
      // Si può riprovare subito.
      await ref.update({ reviewLock: FieldValue.delete() }).catch(() => {});
      throw e;
    }
    // Il rifiuto finisce nel registro tramite removedReports.
    await logAdminAction({
      action: 'approve',
      actorUid: request.auth.uid,
      targetType: 'report',
      targetId: reportId,
      targetLabel: report.address,
    });
    return { approved: true };
  }

  if (report.photoPath) {
    await getStorage().bucket().file(report.photoPath).delete({ ignoreNotFound: true });
  }
  if (report.uid) {
    await notify(report.uid, {
      type: 'report_rejected',
      report,
      params: { note },
    });
  }
  return { approved: false };
});

// ── Pannello admin: dati privati degli utenti ──────────────────────────────
// L'elenco (pagine da users/, più recenti prima) lo legge l'app; email,
// verifica e ultimo accesso stanno in Firebase Auth e li vede solo il server.
// Email e ultimo accesso arrivano solo al superadmin: gli admin sono
// referenti esterni e non devono vedere dati personali.
// Qui anche punti e numero di segnalazioni: il conteggio di Firestore nel
// browser (count()) non funziona con dart2js.
// { uids: string[] (max 50) } → { users: [{ uid, email?, emailVerified,
// lastSignInAt?, points, reports }] }
exports.adminUserDetails = onCall(async (request) => {
  const privateData = (await requireAdmin(request)) === 'superadmin';
  const uids = request.data?.uids;
  if (!Array.isArray(uids) || uids.length > 50 || !uids.every((u) => typeof u === 'string')) {
    throw new HttpsError('invalid-argument', 'uids: elenco di massimo 50 id.');
  }
  if (uids.length === 0) return { users: [] };
  const [res, boards, counts] = await Promise.all([
    getAuth().getUsers(uids.map((uid) => ({ uid }))),
    db.getAll(...uids.map((uid) => db.doc(`leaderboard/${uid}`))),
    Promise.all(uids.map((uid) =>
      db.collection('reports').where('uid', '==', uid).count().get())),
  ]);
  const stats = new Map(uids.map((uid, i) => [uid, {
    points: boards[i].get('points') ?? 0,
    reports: counts[i].data().count,
  }]));
  return {
    users: res.users.map((u) => ({
      uid: u.uid,
      emailVerified: u.emailVerified,
      ...(privateData && {
        email: u.email ?? null,
        lastSignInAt: u.metadata.lastSignInTime
          ? new Date(u.metadata.lastSignInTime).toISOString()
          : null,
      }),
      ...stats.get(u.uid),
    })),
  };
});

// Approvata: punto all'autore, avviso all'autore e ai vicini.
exports.onReportApproved = onDocumentUpdated('reports/{reportId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (!isPending(before) || isPending(after)) return;
  const reportId = event.params.reportId;
  await awardPoints(after.uid, `report_${reportId}`, POINTS.report);
  if (after.uid) {
    await notify(after.uid, {
      type: 'report_approved',
      report: after,
      params: { points: POINTS.report },
      reportId,
    });
  }
  await notifyNearby(reportId, after);
});

// ── Ruoli e registro delle azioni degli admin ─────────────────────────────
// adminLog/{id}: { action, actorUid, actorName, targetType ('report' |
// 'user'), targetId, targetLabel, reason, at }. Lo scrive solo il server, lo
// legge solo il superadmin (Amministrazione → Registro azioni). Chi ha agito
// arriva dai campi firmati che le regole Firestore impongono: removedBy,
// restoredBy, blockedBy, roleBy (approvazioni: reviewReport).
async function logAdminAction({ action, actorUid, targetType, targetId, targetLabel, reason }) {
  try {
    await db.collection('adminLog').add({
      action,
      actorUid: actorUid ?? null,
      actorName: await usernameOf(actorUid),
      targetType,
      targetId,
      targetLabel: typeof targetLabel === 'string' ? targetLabel.slice(0, 120) : null,
      reason: typeof reason === 'string' && reason.trim() ? reason.trim().slice(0, 300) : null,
      at: FieldValue.serverTimestamp(),
    });
  } catch (e) {
    // Il registro non deve mai far fallire l'azione.
    logger.error('adminLog non scritto', { action, targetId, error: e.message });
  }
}

// Rimozione (moderazione) o rifiuto (reviewReport) di una segnalazione.
exports.logReportRemoved = onDocumentCreated('removedReports/{reportId}', (event) => {
  const data = event.data.data();
  return logAdminAction({
    action: data.rejected === true ? 'reject' : 'remove',
    actorUid: data.removedBy,
    targetType: 'report',
    targetId: event.params.reportId,
    targetLabel: data.address,
    reason: data.reason ?? data.removalReason,
  });
});

// Segnalazione "sparita" rimessa sulla mappa da un admin.
exports.logReportRestored = onDocumentUpdated('reports/{reportId}', (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (before.status !== 'sparita' || after.status === 'sparita' || !after.restoredBy) return null;
  return logAdminAction({
    action: 'restore',
    actorUid: after.restoredBy,
    targetType: 'report',
    targetId: event.params.reportId,
    targetLabel: after.address,
  });
});

// Blocco/sblocco e cambi di ruolo. Allinea anche la claim `admin` del token,
// che usano le regole di Storage (foto in approvazione, rimozione foto): lì
// una revoca arriva al rinnovo del token (al massimo un'ora).
exports.onUserUpdated = onDocumentUpdated('users/{uid}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  const uid = event.params.uid;
  const label = after.username ?? before.username;

  if ((before.blocked === true) !== (after.blocked === true)) {
    await logAdminAction({
      action: after.blocked === true ? 'block' : 'unblock',
      actorUid: after.blockedBy,
      targetType: 'user',
      targetId: uid,
      targetLabel: label,
    });
  }

  const wasAdmin = ADMIN_ROLES.includes(before.role);
  const isAdmin = ADMIN_ROLES.includes(after.role);
  if (before.role === after.role) return;
  adminCache.at = 0;
  try {
    const user = await getAuth().getUser(uid);
    const claims = { ...(user.customClaims ?? {}) };
    if (isAdmin) claims.admin = true;
    else delete claims.admin;
    await getAuth().setCustomUserClaims(uid, claims);
  } catch (e) {
    logger.error('claim admin non aggiornata', { uid, error: e.message });
  }
  if (wasAdmin !== isAdmin && after.roleBy) {
    await logAdminAction({
      action: isAdmin ? 'grantAdmin' : 'revokeAdmin',
      actorUid: after.roleBy,
      targetType: 'user',
      targetId: uid,
      targetLabel: label,
    });
  }
});

// ── Pagina pubblica di un trashpot condiviso ───────────────────────────────
// trashpotting.com/t/{reportId} (rewrite in firebase.json), vedi share_page.js.
exports.sharePage = onRequest({ maxInstances: 2 }, async (req, res) => {
  const reportId = decodeURIComponent(req.path.split('/').filter(Boolean).pop() ?? '');
  const valid = /^[A-Za-z0-9_-]{1,64}$/.test(reportId);
  const snap = valid ? await db.doc(`reports/${reportId}`).get() : { exists: false };
  const { status, html } = renderSharePage(reportId, snap, req);
  res.set('Cache-Control', status === 200 ? 'private, max-age=300' : 'no-cache');
  res.set('Vary', 'Accept-Language');
  res.status(status).type('html').send(html);
});

// ── Mail di verifica e di reset password, spedite da noi ───────────────────
// I modelli delle mail nella console Firebase non sono modificabili su questo
// progetto: il link lo genera Firebase (Admin SDK), la mail la scriviamo noi
// (emails.js, italiano/inglese) e la spedisce Resend da noreply@trashpotting.com.
// Il link porta alla nostra pagina trashpotting.com/auth (hosting/auth.html).
// Chiave: firebase functions:secrets:set RESEND_API_KEY
const RESEND_API_KEY = defineSecret('RESEND_API_KEY');
const MAIL_FROM = 'Trashpotting <noreply@trashpotting.com>';
const MAIL_MIN_INTERVAL_MS = 60 * 1000;
const MAIL_MAX_PER_DAY = 5;

const mailLang = (value) => (value === 'en' ? 'en' : 'it');

/** Link alla nostra pagina /auth con il codice del link creato da Firebase. */
function authPageLink(firebaseLink, mode, lang) {
  const code = new URL(firebaseLink).searchParams.get('oobCode');
  if (!code) throw new HttpsError('internal', 'Link senza codice.');
  return `${WEB_APP_URL}auth?mode=${mode}&oobCode=${encodeURIComponent(code)}&lang=${lang}`;
}

/**
 * Contro gli abusi: al massimo una mail al minuto e MAIL_MAX_PER_DAY al giorno
 * per [key] (uid o impronta dell'email). mailThrottle/ è solo del server:
 * le regole non lo aprono all'app.
 */
async function throttleMail(key) {
  const ref = db.doc(`mailThrottle/${key}`);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const now = Date.now();
    const day = new Date(now).toISOString().slice(0, 10);
    const last = snap.get('lastAt')?.toMillis?.() ?? 0;
    const count = snap.get('day') === day ? (snap.get('count') ?? 0) : 0;
    if (now - last < MAIL_MIN_INTERVAL_MS || count >= MAIL_MAX_PER_DAY) {
      throw new HttpsError('resource-exhausted', 'Troppe mail richieste: riprova tra poco.');
    }
    tx.set(ref, { lastAt: Timestamp.fromMillis(now), day, count: count + 1 });
  });
}

async function sendMail(to, { subject, html, text }) {
  const res = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${RESEND_API_KEY.value()}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ from: MAIL_FROM, to: [to], subject, html, text }),
  });
  if (!res.ok) {
    logger.error('Resend: invio non riuscito', { status: res.status, body: (await res.text()).slice(0, 500) });
    throw new HttpsError('unavailable', 'Invio della mail non riuscito.');
  }
}

// { lang } → manda la mail di verifica all'utente che chiama.
exports.sendVerificationEmail = onCall({ secrets: [RESEND_API_KEY] }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Devi effettuare il login.');
  const user = await getAuth().getUser(uid);
  if (!user.email) throw new HttpsError('failed-precondition', 'Account senza email.');
  if (user.emailVerified) return { alreadyVerified: true };
  await throttleMail(`verify_${uid}`);
  const lang = mailLang(request.data?.lang);
  const link = authPageLink(await getAuth().generateEmailVerificationLink(user.email), 'verifyEmail', lang);
  await sendMail(user.email, buildEmail('verify', lang, { email: user.email, link }));
  return { sent: true };
});

// { email, lang } → mail per reimpostare la password. Non serve il login.
// Risponde allo stesso modo anche se l'email non ha un account, per non
// rivelare chi è iscritto.
exports.sendPasswordResetEmail = onCall({ secrets: [RESEND_API_KEY] }, async (request) => {
  const email = String(request.data?.email ?? '').trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254) {
    throw new HttpsError('invalid-argument', 'Email non valida.');
  }
  await throttleMail(`reset_${createHash('sha256').update(email).digest('hex').slice(0, 32)}`);
  const lang = mailLang(request.data?.lang);
  let firebaseLink;
  try {
    firebaseLink = await getAuth().generatePasswordResetLink(email);
  } catch (e) {
    if (e.code === 'auth/user-not-found' || e.code === 'auth/email-not-found') return { sent: true };
    throw e;
  }
  const link = authPageLink(firebaseLink, 'resetPassword', lang);
  await sendMail(email, buildEmail('reset', lang, { email, link }));
  return { sent: true };
});
