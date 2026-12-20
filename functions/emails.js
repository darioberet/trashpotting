// Mail di Firebase Auth scritte e spedite da noi (vedi sendVerificationEmail
// e sendPasswordResetEmail in index.js): i modelli della console Firebase
// non sono modificabili su questo progetto. Italiano e inglese.
// Tabelle e stili in linea: sono gli unici affidabili nei client di posta.

const SITE = 'https://trashpotting.com';

const T = {
  it: {
    verify: {
      subject: 'Conferma la tua email · Trashpotting',
      preheader: 'Manca solo un passo: conferma il tuo indirizzo e inizia a ripulire il tuo territorio.',
      title: 'Manca solo un passo!',
      intro: 'Ciao, grazie per esserti unito a Trashpotting. Conferma il tuo indirizzo email per iniziare a segnalare i rifiuti abbandonati e ripulire il tuo territorio insieme agli altri.',
      button: 'Conferma la mia email',
      footer: 'Hai ricevuto questa email perché {email} è stato usato per registrarsi a Trashpotting. Se non sei stato tu, puoi ignorarla.',
    },
    reset: {
      subject: 'Reimposta la password · Trashpotting',
      preheader: 'Scegli una nuova password per il tuo account Trashpotting.',
      title: 'Nuova password',
      intro: 'Abbiamo ricevuto una richiesta per reimpostare la password del tuo account Trashpotting. Tocca il pulsante per sceglierne una nuova: il link vale 1 ora.',
      button: 'Scegli una nuova password',
      footer: 'Hai ricevuto questa email perché è stato chiesto un reset della password per {email}. Se non sei stato tu, ignorala: la password resta quella di prima.',
    },
    whatNext: 'COSA TI ASPETTA',
    step1: '<strong>Segnala</strong> un cumulo di rifiuti con una foto',
    step2: '<strong>Pulisci</strong> da solo o organizza un evento di gruppo',
    step3: '<strong>Scala la classifica</strong> di chi fa di più per il territorio',
    fallback: 'Il pulsante non funziona? Copia questo indirizzo nel browser:',
    heroAlt: 'Volontari che ripuliscono un\'area verde',
  },
  en: {
    verify: {
      subject: 'Confirm your email · Trashpotting',
      preheader: 'Just one more step: confirm your address and start cleaning up your area.',
      title: 'Just one more step!',
      intro: 'Hi, thanks for joining Trashpotting. Confirm your email address to start reporting dumped trash and cleaning up your area together with others.',
      button: 'Confirm my email',
      footer: 'You received this email because {email} was used to sign up for Trashpotting. If it wasn\'t you, you can ignore it.',
    },
    reset: {
      subject: 'Reset your password · Trashpotting',
      preheader: 'Choose a new password for your Trashpotting account.',
      title: 'New password',
      intro: 'We received a request to reset the password for your Trashpotting account. Tap the button to choose a new one: the link is valid for 1 hour.',
      button: 'Choose a new password',
      footer: 'You received this email because a password reset was requested for {email}. If it wasn\'t you, ignore it: your password stays the same.',
    },
    whatNext: 'WHAT\'S NEXT',
    step1: '<strong>Report</strong> a pile of trash with a photo',
    step2: '<strong>Clean up</strong> on your own or organize a group event',
    step3: '<strong>Climb the leaderboard</strong> of who does the most for the area',
    fallback: 'Button not working? Copy this address into your browser:',
    heroAlt: 'Volunteers cleaning up a green area',
  },
};

function esc(value) {
  return String(value ?? '').replace(/[&<>"']/g, (c) => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', '\'': '&#39;',
  })[c]);
}

const pill = (text) => `<span style="color:#7A5200;background:#FFF3CF;border-radius:8px;padding:1px 6px;font-weight:800;font-size:13px;">${text}</span>`;

function step(n, html) {
  return `<tr>
  <td width="40" style="padding:6px 0;vertical-align:top;"><div style="width:32px;height:32px;line-height:32px;border-radius:16px;background:#E4F3EA;color:#064E3B;font-weight:800;font-size:15px;text-align:center;">${n}</div></td>
  <td style="padding:6px 0 6px 8px;font-size:15px;line-height:21px;color:#10231D;">${html}</td>
</tr>`;
}

/**
 * Mail [type] ('verify' | 'reset') in [lang] ('it' | 'en') per [email],
 * con il pulsante verso [link]. Restituisce { subject, html, text }.
 */
function buildEmail(type, lang, { email, link }) {
  const t = T[lang] ?? T.it;
  const m = t[type];
  const footer = esc(m.footer).replace('{email}', esc(email));
  const steps = type === 'verify'
    ? `<tr>
  <td style="padding:24px 28px 4px;">
    <p style="margin:0 0 12px;font-size:13px;font-weight:800;letter-spacing:0.8px;color:#52615B;">${esc(t.whatNext)}</p>
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
      ${step(1, `${t.step1} ${pill('+1 pt')}`)}
      ${step(2, `${t.step2} ${pill('+2 pt')}`)}
      ${step(3, t.step3)}
    </table>
  </td>
</tr>`
    : '';
  const hero = type === 'verify'
    ? `<tr>
  <td align="center" style="background:#E4F3EA;padding:24px 28px 8px;">
    <img src="${SITE}/email/hero.png" width="240" alt="${esc(t.heroAlt)}" style="display:block;width:240px;max-width:100%;height:auto;">
  </td>
</tr>`
    : '';

  const html = `<!DOCTYPE html>
<html lang="${lang}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<title>${esc(m.subject)}</title>
</head>
<body style="margin:0;padding:0;background:#FAF7F0;">
<div style="display:none;max-height:0;overflow:hidden;opacity:0;">${esc(m.preheader)}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background:#FAF7F0;padding:24px 12px;font-family:'Figtree',Arial,Helvetica,sans-serif;">
  <tr>
    <td align="center">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:520px;background:#FFFFFF;border-radius:24px;overflow:hidden;border:1px solid #CDEBDB;">
        <tr>
          <td style="background:#0E3B2E;padding:20px 28px;">
            <table role="presentation" cellpadding="0" cellspacing="0" border="0">
              <tr>
                <td style="vertical-align:middle;"><img src="${SITE}/email/logo.png" width="44" height="44" alt="" style="display:block;border-radius:12px;"></td>
                <td style="vertical-align:middle;padding-left:12px;font-size:22px;font-weight:800;color:#FFFFFF;letter-spacing:-0.3px;">Trashpotting</td>
              </tr>
            </table>
          </td>
        </tr>
        ${hero}
        <tr>
          <td style="padding:28px 28px 8px;">
            <h1 style="margin:0 0 10px;font-size:26px;line-height:32px;font-weight:800;color:#10231D;letter-spacing:-0.5px;">${esc(m.title)}</h1>
            <p style="margin:0;font-size:16px;line-height:24px;color:#52615B;">${esc(m.intro)}</p>
          </td>
        </tr>
        <tr>
          <td align="center" style="padding:24px 28px 8px;">
            <a href="${esc(link)}" style="display:inline-block;background:#FFC53D;color:#2A1B00;font-size:17px;font-weight:800;text-decoration:none;padding:16px 36px;border-radius:16px;border-bottom:4px solid #D99A00;">${esc(m.button)}</a>
          </td>
        </tr>
        ${steps}
        <tr>
          <td style="padding:24px 28px 28px;">
            <p style="margin:0 0 6px;font-size:13px;line-height:19px;color:#87938E;">${esc(t.fallback)}</p>
            <p style="margin:0;font-size:12px;line-height:18px;word-break:break-all;"><a href="${esc(link)}" style="color:#0B7A5C;">${esc(link)}</a></p>
          </td>
        </tr>
      </table>
      <p style="max-width:520px;margin:16px auto 0;font-size:12px;line-height:18px;color:#87938E;text-align:center;">${footer}</p>
    </td>
  </tr>
</table>
</body>
</html>`;

  const text = [
    m.title,
    '',
    m.intro,
    '',
    `${m.button}: ${link}`,
    '',
    m.footer.replace('{email}', email),
  ].join('\n');

  return { subject: m.subject, html, text };
}

module.exports = { buildEmail };
