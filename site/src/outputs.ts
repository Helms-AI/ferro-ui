import { readFile, showLibraryHtml, terminalText } from './library';

type Output = 'web' | 'terminal' | 'swiftui';
const isOutput = (value: string): value is Output => value === 'web' || value === 'terminal' || value === 'swiftui';
const NOTES: Record<Output, string> = {
  web: 'One HTML file with its styles inside. No framework, and nothing to bundle.',
  terminal: '24-bit colour codes and plain text. It lists the screen from top to bottom, and has no columns.',
  swiftui: 'A JSON description of the screen. Your SwiftUI app has to read it and draw it: the library does not include that part.'
};
const NAMES: Record<Output, string> = {
  web: 'The order screen as a web page, with two figures and a list of three orders',
  terminal: 'The order screen as terminal text, with the menu, two figures and three orders',
  swiftui: 'The start of the order screen as JSON'
};

/** The order screen, its source, and the three things the library returns for it. */
export async function startOutputs(): Promise<void> {
  const screen = document.querySelector<HTMLElement>('#screen'), source = document.querySelector('#source');
  const note = document.querySelector('#output-note'), install = document.querySelector('#install-code');
  if (!screen || !source || !note || !install) return;
  const [program, manifest, html, ansi, json] = await Promise.all(['orders.ferro', 'package.ferro', 'orders.html', 'orders.ansi', 'orders.json'].map(readFile));
  if (!program || !manifest || !html || !ansi || !json) return;
  source.textContent = program.slice(program.indexOf('pub fn orders'), program.indexOf('pub fn main')).trim();
  install.textContent = `ferro new app && cd app && cat > package.ferro <<'EOF' && ferro pkg lock\n${manifest.trim()}\nEOF`;

  const show = async (output: Output): Promise<void> => {
    const box = document.createElement(output === 'web' ? 'div' : 'pre');
    box.className = output;
    if (output === 'web') await showLibraryHtml(box, html);
    else if (output === 'terminal') box.append(terminalText(ansi));
    else box.textContent = json.slice(json.indexOf('"toolbars"') > 0 ? json.indexOf('"toolbars"') : 0);
    screen.replaceChildren(box);
    screen.setAttribute('aria-label', NAMES[output]);
    note.textContent = NOTES[output];
  };
  for (const radio of document.querySelectorAll<HTMLInputElement>('[name=output]')) {
    radio.addEventListener('change', () => { if (radio.checked && isOutput(radio.value)) void show(radio.value); });
  }
  await show('web');
}
