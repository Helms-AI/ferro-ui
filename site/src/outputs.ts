import { libraryPage, readFile, showLibraryHtml, terminalText } from './library';
import { reducedMotion } from './motion';

type Output = 'web' | 'terminal' | 'swiftui';
type Plate = 'agents' | 'orders' | 'trains';
const isPlate = (value: string): value is Plate => value === 'agents' || value === 'orders' || value === 'trains';
const TITLES: Record<Plate, string> = { agents: 'Night shift', orders: 'Morning orders', trains: 'Platform 2' };
const isOutput = (value: string): value is Output => value === 'web' || value === 'terminal' || value === 'swiftui';
const NOTES: Record<Output, string> = {
  web: 'One HTML file with its styles inside. No framework, and nothing to bundle.',
  terminal: '24-bit colour codes and plain text. It lists the screen from top to bottom, and has no columns. This page makes dark colours lighter, as many terminals can.',
  swiftui: 'A JSON description of the screen. Your SwiftUI app has to read it and draw it: the library does not include that part.'
};
const KINDS: Record<Output, string> = { web: 'a web page', terminal: 'terminal text', swiftui: 'JSON' };

/** One description, and the three things the library returned for it. */
interface Drawn { readonly source: string; readonly html: string; readonly ansi: string; readonly json: string }
const drawn = new Map<Plate, Promise<Drawn>>();
function read(plate: Plate): Promise<Drawn> {
  const known = drawn.get(plate);
  if (known) return known;
  const files = Promise.all(['ferro', 'html', 'ansi', 'json'].map(kind => readFile(`${plate}.${kind}`))).then(([program = '', html = '', ansi = '', json = '']): Drawn => ({
    source: program.slice(program.indexOf(`pub fn ${plate}`), program.indexOf('pub fn main')).trim(),
    html, ansi, json: json.slice(Math.max(0, json.indexOf('  "nodes"')))
  }));
  drawn.set(plate, files);
  return files;
}

/** The library picks its narrow layout by the width of the window, so the slim screen on the wall is a window of its own. */
async function showInFrame(frame: HTMLIFrameElement, html: string): Promise<void> {
  const page = await libraryPage(html);
  await new Promise<void>(done => {
    frame.addEventListener('load', () => done(), { once: true });
    frame.srcdoc = page;
  });
}

/** Fills the three screens on the wall, and lets the light rise in each. */
async function project(wall: HTMLElement, { html, ansi, json }: Drawn): Promise<void> {
  const shots = [...wall.querySelectorAll<HTMLElement>('.shot')];
  for (const shot of shots) {
    const web = shot.querySelector('iframe'), text = shot.querySelector('pre');
    if (web) await showInFrame(web, html);
    else if (text) text.replaceChildren(shot.dataset['as'] === 'terminal' ? terminalText(ansi) : json.slice(0, 1400));
  }
  if (reducedMotion.matches) return;
  shots.forEach((shot, at) => shot.animate([{ clipPath: 'inset(100% 0 0)' }, { clipPath: 'inset(0)' }], { duration: 480, delay: at * 110, easing: 'cubic-bezier(0.2, 0, 0, 1)', fill: 'backwards' }));
}

/** The screens on the wall, and the same outputs up close with their source. */
export async function startOutputs(): Promise<void> {
  const screen = document.querySelector<HTMLElement>('#screen'), source = document.querySelector('#source'), name = document.querySelector('#source-name');
  const note = document.querySelector('#output-note'), install = document.querySelector('#install-code'), wall = document.querySelector<HTMLElement>('.wall');
  if (!screen || !source || !name || !note || !install || !wall) return;
  let plate: Plate = 'agents', output: Output = 'web';

  const showScreen = async (): Promise<void> => {
    const { html, ansi, json } = await read(plate);
    const box = document.createElement(output === 'web' ? 'div' : 'pre');
    box.className = output;
    if (output === 'web') await showLibraryHtml(box, html);
    else if (output === 'terminal') box.append(terminalText(ansi));
    else box.textContent = json;
    screen.replaceChildren(box);
    screen.setAttribute('aria-label', `The ${TITLES[plate]} screen as ${KINDS[output]}`);
    note.textContent = NOTES[output];
  };
  const putIn = async (next: Plate): Promise<void> => {
    plate = next;
    const all = await read(next);
    if (plate !== next) return;
    source.textContent = all.source;
    name.textContent = `${next}.ferro`;
    await Promise.all([project(wall, all), showScreen()]);
  };
  const fit = new ResizeObserver(([entry]) => { if (entry) wall.style.setProperty('--fit', String(entry.contentRect.width / 400)); });
  const first = wall.querySelector('.shot');
  if (first) fit.observe(first);
  for (const radio of document.querySelectorAll<HTMLInputElement>('[name=output]')) {
    radio.addEventListener('change', () => { if (radio.checked && isOutput(radio.value)) { output = radio.value; void showScreen(); } });
  }
  for (const radio of document.querySelectorAll<HTMLInputElement>('[name=plate]')) {
    radio.addEventListener('change', () => { if (radio.checked && isPlate(radio.value)) void putIn(radio.value); });
  }
  const chosen = document.querySelector<HTMLInputElement>('[name=plate]:checked')?.value ?? '';
  await putIn(isPlate(chosen) ? chosen : 'agents');
  install.textContent = `ferro new app && cd app && cat > package.ferro <<'EOF' && ferro pkg lock\n${(await readFile('package.ferro')).trim()}\nEOF`;
}
