const scroller = document.querySelector("main");
const panels = [...document.querySelectorAll("section")];
const links = [...document.querySelectorAll("nav a")];
const calm = matchMedia("(prefers-reduced-motion: reduce)");

const position = (panel) => panel.offsetLeft - panels[0].offsetLeft;
const distance = (panel) => Math.abs(position(panel) - scroller.scrollLeft);
const current = () => panels.reduce((best, panel, i) => (distance(panel) < distance(panels[best]) ? i : best), 0);

function go(index) {
  const panel = panels[Math.max(0, Math.min(index, panels.length - 1))];
  scroller.scrollTo({ left: position(panel), behavior: calm.matches ? "auto" : "smooth" });
}

function update() {
  const active = current();
  panels.forEach((panel, i) => panel.classList.toggle("away", i !== active));
  links.forEach((link, i) => (i === active ? link.setAttribute("aria-current", "true") : link.removeAttribute("aria-current")));
}
scroller.addEventListener("scroll", () => requestAnimationFrame(update), { passive: true });

for (const link of document.querySelectorAll('a[href^="#"]')) {
  link.addEventListener("click", (event) => {
    event.preventDefault();
    go(panels.findIndex((panel) => `#${panel.id}` === link.hash));
  });
}

// One wheel gesture moves one panel, whichever way the wheel turns.
let lastWheel = 0;
scroller.addEventListener(
  "wheel",
  (event) => {
    if (event.ctrlKey || Math.abs(event.deltaX) > Math.abs(event.deltaY)) return;
    event.preventDefault();
    const fresh = event.timeStamp - lastWheel > 160;
    lastWheel = event.timeStamp;
    if (fresh) go(current() + Math.sign(event.deltaY));
  },
  { passive: false },
);

addEventListener("keydown", (event) => {
  if (event.ctrlKey || event.altKey || event.metaKey) return;
  const step = { ArrowRight: 1, ArrowDown: 1, PageDown: 1, ArrowLeft: -1, ArrowUp: -1, PageUp: -1 }[event.key];
  if (!step) return;
  event.preventDefault();
  go(current() + step);
});

update();
