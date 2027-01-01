import './fonts';
import './tokens.css';
import './base.css';
import './site.css';
import { startCopy } from './copy';
import { startMotion } from './motion';
import { startControls } from './controls';
import { startOutputs } from './outputs';

startMotion();
startCopy();

const casting = document.querySelector<HTMLElement>('.casting');
for (const radio of document.querySelectorAll<HTMLInputElement>('[name=wide]')) {
  radio.addEventListener('change', () => { if (casting && radio.checked) casting.dataset['wide'] = radio.value; });
}
void startOutputs();

// The catalogue is large, so it loads when the visitor gets near it.
const section = document.querySelector('#controls');
if (section) {
  const near = new IntersectionObserver(entries => {
    if (!entries.some(entry => entry.isIntersecting)) return;
    near.disconnect();
    void startControls();
  }, { rootMargin: '900px' });
  near.observe(section);
}
