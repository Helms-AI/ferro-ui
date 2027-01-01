import { readFile, showLibraryHtml } from './library';

interface Control { name: string; title: string; group: string; file: string; code: string; html: string; text: string; styles: string[] }

function isControls(value: unknown): value is Control[] {
  return Array.isArray(value) && value.every(item => typeof item === 'object' && item !== null && 'name' in item && 'html' in item);
}

/** A searchable list of every control, and one of them drawn. */
export async function startControls(): Promise<void> {
  const get = <T extends HTMLElement>(id: string, type: new () => T): T => {
    const found = document.getElementById(id);
    if (!(found instanceof type)) throw new Error(`#${id} is missing`);
    return found;
  };
  const find = get('find', HTMLInputElement), group = get('group', HTMLSelectElement), names = get('names', HTMLElement);
  const stage = get('control-stage', HTMLElement), count = get('found', HTMLElement);
  const parsed: unknown = JSON.parse(await readFile('controls.json'));
  if (!isControls(parsed)) return;
  const all = parsed.sort((a, b) => a.title.localeCompare(b.title));
  for (const name of [...new Set(all.map(control => control.group))].sort()) group.add(new Option(name, name));

  let shown: Control[] = [];
  let chosen = all.find(control => control.name === 'DateRangePicker') ?? all[0];

  const draw = async (control: Control): Promise<void> => {
    chosen = control;
    for (const option of names.querySelectorAll('[role=option]')) option.setAttribute('aria-selected', String(option.id === `c-${control.name}`));
    names.setAttribute('aria-activedescendant', `c-${control.name}`);
    get('control-title', HTMLElement).textContent = control.title;
    get('control-file', HTMLElement).textContent = control.file;
    get('control-text', HTMLElement).textContent = control.text.replace(/\x1b\[[0-9;]*m/g, '');
    get('control-code', HTMLElement).textContent = control.code;
    const needs = get('control-needs', HTMLElement);
    needs.replaceChildren(control.styles.length ? 'Styles to include: ' : 'The shared styles are enough for this one.');
    control.styles.forEach((style, at) => {
      const code = document.createElement('code');
      code.textContent = style;
      needs.append(at ? ', ' : '', code);
    });
    stage.setAttribute('aria-label', `${control.title}, drawn as a web page`);
    await showLibraryHtml(stage, control.html);
    const page = stage.shadowRoot?.querySelector('.page');
    if (page && !page.textContent?.trim() && !page.querySelector('svg, input, button, img')) {
      const empty = document.createElement('p');
      empty.textContent = 'This one is only a surface or a space. It shows nothing until you put something in it.';
      page.append(empty);
    }
  };
  const reveal = (): void => {
    const option = names.querySelector<HTMLElement>('[aria-selected=true]');
    if (!option) return;
    if (option.offsetTop < names.scrollTop) names.scrollTop = option.offsetTop;
    const below = option.offsetTop + option.offsetHeight - names.clientHeight;
    if (below > names.scrollTop) names.scrollTop = below;
  };
  const list = (): void => {
    const words = find.value.toLowerCase().split(/\s+/).filter(Boolean);
    shown = all.filter(control => (!group.value || control.group === group.value) && words.every(word => `${control.title} ${control.name} ${control.group}`.toLowerCase().includes(word)));
    names.replaceChildren(...shown.map(control => {
      const option = document.createElement('div');
      option.id = `c-${control.name}`;
      option.setAttribute('role', 'option');
      option.setAttribute('aria-selected', 'false');
      option.textContent = control.title;
      option.addEventListener('click', () => void draw(control));
      return option;
    }));
    count.textContent = shown.length === 0 ? 'No control has that name. Try a shorter word.' : `${shown.length} ${shown.length === 1 ? 'control' : 'controls'}`;
    const next = chosen && shown.includes(chosen) ? chosen : shown[0];
    if (next) void draw(next).then(reveal);
  };
  names.addEventListener('keydown', event => {
    const at = chosen ? shown.indexOf(chosen) : -1;
    const to = { ArrowDown: at + 1, ArrowUp: at - 1, Home: 0, End: shown.length - 1, PageDown: Math.min(at + 10, shown.length - 1), PageUp: Math.max(at - 10, 0) }[event.key];
    const next = to === undefined ? undefined : shown[to];
    if (to === undefined) return;
    event.preventDefault();
    if (next) void draw(next).then(reveal);
  });
  find.addEventListener('input', list);
  group.addEventListener('change', list);
  list();
}
