// Crea assets/fonts/trash_icons.ttf dalle icone in tool/icon_font/svg.
// Le icone su misura (tipi di rifiuto) diventano un font come Phosphor, così
// si usano come IconData ovunque: marker della mappa, schede, Segnala.
//
// Uso: cd tool/icon_font && npm install && node build.js
//
// Gli SVG sono disegnati a linee (griglia 24×24, `stroke`), ma un font
// accetta solo forme piene: ogni icona viene disegnata in grande (resvg) e
// ricalcata in curve (potrace). Per aggiungerne una: metterla in svg/,
// aggiungerla a GLYPHS col primo codice libero e dichiararla in
// lib/theme/app_icons.dart.
const fs = require('fs');
const path = require('path');
const { Readable } = require('stream');
const { Resvg } = require('@resvg/resvg-js');
const potrace = require('potrace');
const { SVGIcons2SVGFontStream } = require('svgicons2svgfont');
const svg2ttf = require('svg2ttf');

const GLYPHS = [
  { file: 'trash_bag.svg', code: 0xe900 },
  { file: 'dump.svg', code: 0xe901 },
];
// Lato in pixel del disegno da ricalcare: più è grande, più le curve sono
// fedeli.
const SIZE = 960;
const OUT = path.join(__dirname, '../../assets/fonts/trash_icons.ttf');

/** Sotto-percorsi di un path assoluto (M, L, C, Z come quelli di potrace). */
function parseSubpaths(d) {
  const tokens = d.match(/[MLCZ]|-?[\d.]+/g);
  const subs = [];
  let cur = null;
  let cmd = null;
  for (let i = 0; i < tokens.length; ) {
    const t = tokens[i];
    if (/[MLCZ]/.test(t)) {
      cmd = t;
      i++;
      if (cmd === 'Z') cur = null;
      continue;
    }
    const n = cmd === 'C' ? 6 : 2;
    const v = tokens.slice(i, i + n).map(Number);
    i += n;
    if (cmd === 'M') {
      cur = { start: [v[0], v[1]], segs: [] };
      subs.push(cur);
      cmd = 'L';
    } else if (cmd === 'L') {
      cur.segs.push({ c: 'L', p: [[v[0], v[1]]] });
    } else {
      cur.segs.push({ c: 'C', p: [[v[0], v[1]], [v[2], v[3]], [v[4], v[5]]] });
    }
  }
  return subs;
}

/** Poligono approssimato (punti e punti di controllo): basta per verso e contenimento. */
const outline = (sp) => [sp.start, ...sp.segs.flatMap((g) => g.p)];

const area = (p) =>
  p.reduce((a, [x, y], i) => {
    const [nx, ny] = p[(i + 1) % p.length];
    return a + x * ny - nx * y;
  }, 0) / 2;

function inside([x, y], poly) {
  let c = false;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    const [xi, yi] = poly[i];
    const [xj, yj] = poly[j];
    if (yi > y !== yj > y && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) c = !c;
  }
  return c;
}

function reverse(sp) {
  const ends = [sp.start, ...sp.segs.map((g) => g.p[g.p.length - 1])];
  const segs = [];
  for (let i = sp.segs.length - 1; i >= 0; i--) {
    const g = sp.segs[i];
    const to = ends[i];
    segs.push(g.c === 'C' ? { c: 'C', p: [g.p[1], g.p[0], to] } : { c: 'L', p: [to] });
  }
  return { start: ends[ends.length - 1], segs };
}

/**
 * I font riempiono con la regola "nonzero": ogni buco deve girare al
 * contrario del contorno che lo contiene. Si orienta ogni sotto-percorso in
 * base a quanti altri lo contengono.
 */
function toNonZero(d) {
  const subs = parseSubpaths(d);
  const polys = subs.map(outline);
  return subs
    .map((sp, i) => {
      const depth = polys.filter((q, j) => j !== i && inside(polys[i][0], q)).length;
      const ok = area(polys[i]) > 0 === (depth % 2 === 1);
      const r = ok ? sp : reverse(sp);
      return (
        'M' + r.start.join(' ') +
        r.segs.map((g) => g.c + g.p.map((p) => p.join(' ')).join(' ')).join('') + 'Z'
      );
    })
    .join('');
}

/** SVG a linee → SVG con un solo path pieno, stesso riquadro. */
async function toFilledSvg(svg) {
  const png = new Resvg(svg.replace(/currentColor/g, '#000'), {
    fitTo: { mode: 'width', value: SIZE },
    background: '#ffffff',
  })
    .render()
    .asPng();
  const traced = await new Promise((resolve, reject) =>
    potrace.trace(png, { threshold: 128, turdSize: 20, optTolerance: 0.4 }, (err, out) =>
      err ? reject(err) : resolve(out),
    ),
  );
  const d = traced.match(/ d="([^"]+)"/)[1];
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${SIZE} ${SIZE}"><path d="${toNonZero(d)}"/></svg>`;
}

(async () => {
  const fontStream = new SVGIcons2SVGFontStream({
    fontName: 'TrashIcons',
    fontHeight: 1000,
    log: () => {},
  });
  let svgFont = '';
  fontStream.on('data', (c) => (svgFont += c));
  const done = new Promise((r) => fontStream.on('end', r));
  for (const g of GLYPHS) {
    const filled = await toFilledSvg(fs.readFileSync(path.join(__dirname, 'svg', g.file), 'utf8'));
    const s = Readable.from([filled]);
    s.metadata = { name: path.basename(g.file, '.svg'), unicode: [String.fromCodePoint(g.code)] };
    fontStream.write(s);
  }
  fontStream.end();
  await done;
  const ttf = svg2ttf(svgFont, {});
  fs.writeFileSync(OUT, Buffer.from(ttf.buffer));
  console.log(`Scritto ${path.relative(process.cwd(), OUT)} (${ttf.buffer.length} byte)`);
})();
