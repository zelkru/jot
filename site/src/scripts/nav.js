// Marks the section on screen in the navigation.
const sections = [...document.querySelectorAll("section")];
const links = [...document.querySelectorAll("nav a")];

function update() {
  const atEnd = innerHeight + scrollY >= document.documentElement.scrollHeight - 2;
  const passed = sections.filter((section) => section.getBoundingClientRect().top < innerHeight / 2);
  const active = atEnd ? sections.at(-1) : (passed.at(-1) ?? sections[0]);
  for (const link of links) {
    if (link.hash === `#${active.id}`) link.setAttribute("aria-current", "true");
    else link.removeAttribute("aria-current");
  }
}

addEventListener("scroll", update, { passive: true });
addEventListener("resize", update);
update();
