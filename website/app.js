const themeButton = document.querySelector('#theme');
const root = document.documentElement;
function setTheme(theme) {
  root.dataset.theme = theme;
  themeButton.textContent = theme === 'dark' ? '☼' : '☾';
  themeButton.setAttribute('aria-label', theme === 'dark' ? 'Açık temaya geç' : 'Koyu temaya geç');
}
try { setTheme(localStorage.getItem('alpbah-theme') || (matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark')); } catch { setTheme('dark'); }
themeButton.addEventListener('click', () => { const theme = root.dataset.theme === 'dark' ? 'light' : 'dark'; setTheme(theme); try { localStorage.setItem('alpbah-theme', theme); } catch {} });
const dialog = document.querySelector('#lightbox');
const largeImage = document.querySelector('#large-image');
document.querySelectorAll('.shot').forEach(shot => shot.addEventListener('click', () => {
  largeImage.src = shot.dataset.full;
  largeImage.alt = shot.querySelector('img').alt;
  document.querySelector('#caption').textContent = shot.dataset.caption;
  dialog.showModal();
}));
document.querySelector('#close').addEventListener('click', () => dialog.close());
dialog.addEventListener('click', event => { if (event.target === dialog) dialog.close(); });
