// The color switch. With no stored selection the page has no class, and the
// stylesheet follows the system setting. This file runs in the head, before
// the first paint, so a stored selection shows no flash of the other colors.
(function () {
  var root = document.documentElement;
  var stored = null;
  try {
    stored = localStorage.getItem('theme');
  } catch (error) {
    // A browser can refuse storage. The page then follows the system.
  }
  if (stored === 'dark' || stored === 'light') root.classList.add(stored);

  document.addEventListener('click', function (event) {
    if (!event.target.closest('[data-theme-toggle]')) return;
    var dark =
      root.classList.contains('dark') ||
      (!root.classList.contains('light') &&
        window.matchMedia('(prefers-color-scheme: dark)').matches);
    var next = dark ? 'light' : 'dark';
    root.classList.remove('dark', 'light');
    root.classList.add(next);
    try {
      localStorage.setItem('theme', next);
    } catch (error) {
      // The selection then lasts for this page only.
    }
  });
})();
