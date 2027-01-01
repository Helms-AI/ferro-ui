/** Files that Ferro UI wrote. */
const base = new URL('data/', document.baseURI);

export async function readFile(name: string): Promise<string> {
  const reply = await fetch(new URL(name, base));
  if (!reply.ok) throw new Error(`${name} did not load`);
  return reply.text();
}

let sheet: Promise<CSSStyleSheet> | undefined;
/** The library's own styles, kept apart from the styles of this page. */
export function librarySheet(): Promise<CSSStyleSheet> {
  sheet ??= readFile('controls.css').then(css => new CSSStyleSheet().replace(css));
  return sheet;
}

/** Shows HTML from the library in a box of its own. It is a picture of the control, so nothing in it takes focus. */
export async function showLibraryHtml(box: HTMLElement, html: string): Promise<void> {
  const root = box.shadowRoot ?? box.attachShadow({ mode: 'open' });
  const styles = await librarySheet();
  const frame = new CSSStyleSheet();
  frame.replaceSync(':host{display:block}.page{min-height:0;height:auto;background:none;overflow:visible;position:relative;transform:translate(0)}.page .ui-shell{min-height:0;height:auto}');
  root.adoptedStyleSheets = [styles, frame];
  const page = document.createElement('div');
  page.className = 'page';
  page.inert = true;
  page.innerHTML = html;
  root.replaceChildren(page);
}

/** HTML from the library as a whole page, for a window of its own. */
export async function libraryPage(html: string): Promise<string> {
  const styles = (await readFile('controls.css')).replaceAll(':host', ':root');
  return `<!doctype html><html lang="en"><title>Sample</title><style>${styles}html,body{margin:0;overflow:hidden;background:var(--ui-bg-canvas)}body{font-family:var(--ui-font-sans);color:var(--ui-text-primary)}.page{min-height:0;height:auto;background:none}.page .ui-shell{min-height:0;height:auto}</style><body inert><div class="page">${html}</div></body></html>`;
}

type Rgb = readonly [number, number, number];
const linear = (value: number): number => { const part = value / 255; return part <= 0.04045 ? part / 12.92 : ((part + 0.055) / 1.055) ** 2.4; };
const light = ([r, g, b]: Rgb): number => 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b);
const lift = (value: number): number => Math.min(255, Math.ceil(value + (255 - value) * 0.06));
/** Makes a colour lighter until it has a contrast of 7:1 on the lightest dark panel, like the minimum contrast setting of a terminal. */
function readable(rgb: Rgb): Rgb {
  const ground = light([14, 20, 34]);
  let [r, g, b] = rgb;
  while ((light([r, g, b]) + 0.05) / (ground + 0.05) < 7.1) [r, g, b] = [lift(r), lift(g), lift(b)];
  return [r, g, b];
}

/** Turns 24-bit terminal colors into elements. */
export function terminalText(raw: string): DocumentFragment {
  const out = document.createDocumentFragment();
  let color = '';
  for (const part of raw.split(/(\x1b\[[0-9;]*m)/)) {
    const code = /^\x1b\[([0-9;]*)m$/.exec(part)?.[1];
    if (code === undefined) {
      if (!part) continue;
      const span = document.createElement('span');
      span.textContent = part;
      if (color) span.style.color = color;
      out.append(span);
    } else if (code.startsWith('38;2;')) {
      const [r = 0, g = 0, b = 0] = code.slice(5).split(';').map(Number);
      color = `rgb(${readable([r, g, b]).join(' ')})`;
    }
    else if (code === '0' || code === '') color = '';
  }
  return out;
}
