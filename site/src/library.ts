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
    } else if (code.startsWith('38;2;')) color = `rgb(${code.slice(5).split(';').join(' ')})`;
    else if (code === '0' || code === '') color = '';
  }
  return out;
}
