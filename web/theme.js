// The color switch, and the live frames of the demo. With no stored selection the page has no class, and the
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

  var system = window.matchMedia('(prefers-color-scheme: dark)');
  function isDark() {
    return (
      root.classList.contains('dark') ||
      (!root.classList.contains('light') && system.matches)
    );
  }

  document.addEventListener('click', function (event) {
    if (!event.target.closest('[data-theme-toggle]')) return;
    var next = isDark() ? 'light' : 'dark';
    root.classList.remove('dark', 'light');
    root.classList.add(next);
    paintAll();
    try {
      localStorage.setItem('theme', next);
    } catch (error) {
      // The selection then lasts for this page only.
    }
  });

  // The live frames of the demo (NAK-1481). A frame waits in a template next
  // to its picture. The picture stays until the app in the frame is ready,
  // and for a reader who asked for less motion.
  var frames = [];

  // The demo follows the system only. Set its dark rules on or off, so that
  // it has the colors of this page.
  function paint(frame) {
    var dark = isDark();
    frame.darkRules.forEach(function (rule) {
      rule.media.mediaText = dark ? 'all' : 'not all';
    });
    frame.contentDocument.documentElement.style.colorScheme = dark
      ? 'dark'
      : 'light';
  }

  function paintAll() {
    frames.forEach(function (frame) {
      if (frame.darkRules) paint(frame);
    });
  }

  function findDarkRules(rules) {
    return Array.from(rules).flatMap(function (rule) {
      if (rule.media && /prefers-color-scheme:\s*dark/.test(rule.media.mediaText))
        return [rule];
      return rule.cssRules ? findDarkRules(rule.cssRules) : [];
    });
  }

  // The app gets `least` pixels or more, and the frame shows it smaller. A
  // narrow window has no space for that, so the app gets its own width.
  function fit(box, frame) {
    var least = Number(box.dataset.live);
    var width = box.clientWidth;
    var wide = least > 480 && width < 480 ? width : Math.max(width, least);
    var scale = width / wide;
    frame.style.width = wide + 'px';
    frame.style.height = box.clientHeight / scale + 'px';
    frame.style.transform = 'scale(' + scale + ')';
  }

  // Runs after each load, also when the app loads itself again. The app
  // moves the focus to its heading when it starts: an inert frame cannot
  // take the focus from the page.
  function start(box, frame) {
    var tries = 0;
    delete box.dataset.on;
    frame.inert = true;
    frame.darkRules = null;
    (function wait() {
      var page = frame.contentDocument;
      if (!page || !page.querySelector('#app h1')) {
        // The demo did not load. Its picture stays.
        if (++tries < 100) setTimeout(wait, 100);
        else box.replaceChildren(box.querySelector('.live-still'));
        return;
      }
      frame.darkRules = Array.from(page.styleSheets).flatMap(function (sheet) {
        return findDarkRules(sheet.cssRules);
      });
      paint(frame);
      setTimeout(function () {
        frame.inert = false;
        box.dataset.on = '';
      }, 200);
    })();
  }

  document.addEventListener('DOMContentLoaded', function () {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    function add(box) {
      var parts = box.querySelector('template').content.cloneNode(true);
      var frame = parts.querySelector('iframe');
      frame.inert = true;
      frame.addEventListener('load', function () {
        start(box, frame);
      });
      frames.push(frame);
      new ResizeObserver(function () {
        fit(box, frame);
      }).observe(box);
      fit(box, frame);
      box.append(parts);
    }
    var near = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          near.unobserve(entry.target);
          add(entry.target);
        });
      },
      { rootMargin: '50%' }
    );
    document.querySelectorAll('[data-live]').forEach(function (box) {
      near.observe(box);
    });
    system.addEventListener('change', paintAll);
  });
})();
