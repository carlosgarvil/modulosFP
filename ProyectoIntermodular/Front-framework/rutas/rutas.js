const steps = [
  { title: 'Varias páginas HTML', description: 'En una web tradicional, un enlace pide otro documento al servidor. El navegador carga ese HTML y ejecuta de nuevo sus scripts. Pulsa Inicio y Tareas para simularlo.', key: 'Cada navegación solicita una página nueva. El contador de cargas aumenta en esta simulación.', note: 'Simulación: cada clic representa una nueva carga de documento.', js: `<!-- index.html -->\n<a href="tareas.html">Tareas</a>\n\n<!-- tareas.html: otro documento -->\n<h1>Mis tareas</h1>`, vue: `<!-- En una SPA se mantiene un HTML inicial -->\n<div id="app"></div>\n\n// El router decidirá qué vista mostrar.` },
  { title: 'Una sola página, varias vistas', description: 'En una SPA, JavaScript cambia la vista dentro del documento actual. No hace falta cargar otro HTML al pulsar el enlace. Prueba los dos botones.', key: 'SPA significa Single-Page Application: una página inicial puede mostrar muchas vistas.', note: 'Simulación: cambia la vista, pero no el contador de cargas.', js: `// Enrutado mínimo hecho a mano\nfunction mostrar(vista) {\n  contenido.replaceChildren(vista);\n}\n// Hay que elegir qué vista insertar.`, vue: `const routes = [\n  { path: '/', component: Inicio },\n  { path: '/tareas', component: Tareas }\n];\n\n<!-- Vue Router muestra la vista activa -->\n<router-view></router-view>` },
  { title: 'La URL también cambia', description: 'Una vista necesita una URL para poder copiarla, guardarla y usar Atrás o Adelante. El router relaciona cada ruta con una vista. Fíjate en la barra simulada.', key: 'La ruta identifica la vista; el router traduce esa ruta en contenido.', note: 'Ejemplo: #/tareas identifica la vista Tareas.', js: `window.addEventListener('hashchange', () => {\n  const ruta = window.location.hash;\n  // Elegir la vista correspondiente...\n});`, vue: `const router = VueRouter.createRouter({\n  history: VueRouter.createWebHashHistory(),\n  routes\n});\n\n<router-link to="/tareas">Tareas</router-link>` },
  { title: '¿Qué pasa al recargar?', description: 'Con rutas de tipo #, el servidor recibe la dirección del HTML. El fragmento posterior a # lo interpreta el navegador. Por eso funciona al recargar en GitHub Pages.', key: 'Con URLs sin #, el servidor debe devolver index.html también en las rutas internas.', note: 'Abre la SPA funcional, entra en Tareas, recarga y prueba Atrás.', js: `// URL: ejemplo.github.io/proyecto/spa/#/tareas\n// Servidor: /proyecto/spa/\n// Navegador: #/tareas`, vue: `history: VueRouter.createWebHashHistory()\n\n// createWebHistory() requiere configurar\n// el servidor para las recargas.` },
];

let currentStep = 0, currentPage = 'inicio', loads = 1;
const $ = selector => document.querySelector(selector);
const escapeHtml = value => value.replace(/[&<>"']/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
function highlight(source) {
  const tokens = /<!--[\s\S]*?-->|\/\/[^\n]*|<\/?[a-z][^>]*>|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\b(?:const|let|function|return|window|history|routes|component)\b|\b\d+\b/g;
  let output = '', last = 0;
  for (const match of source.matchAll(tokens)) {
    output += escapeHtml(source.slice(last, match.index));
    const token = match[0];
    const kind = token.startsWith('<!--') || token.startsWith('//') ? 'comment' : token.startsWith('<') ? 'tag' : /^["']/.test(token) ? 'string' : /^\d/.test(token) ? 'number' : 'keyword';
    output += `<span class="syntax-${kind}">${escapeHtml(token)}</span>`;
    last = match.index + token.length;
  }
  return output + escapeHtml(source.slice(last));
}
function renderDemo() {
  $('#demo-url').textContent = currentStep === 0 ? `sitio.test/${currentPage}.html` : `sitio.test/#/${currentPage === 'inicio' ? '' : 'tareas'}`;
  $('#load-count').textContent = `Cargas de HTML: ${loads}`;
  $('#demo-view').innerHTML = currentPage === 'inicio' ? '<strong>Inicio</strong><p>Bienvenidos a la aplicación.</p>' : '<strong>Tareas</strong><p>Estudiar rutas · Entender una SPA</p>';
  $('#demo-note').textContent = steps[currentStep].note;
  document.querySelectorAll('[data-page]').forEach(button => button.classList.toggle('active', button.dataset.page === currentPage));
}
function showStep(index) {
  currentStep = index; currentPage = 'inicio'; loads = 1;
  const step = steps[index];
  $('#step-number').textContent = `Paso ${index + 1} de ${steps.length}`;
  $('#step-title').textContent = step.title;
  $('#step-description').textContent = step.description;
  $('#step-key').textContent = step.key;
  $('#js-code').innerHTML = highlight(step.js);
  $('#vue-code').innerHTML = highlight(step.vue);
  $('#previous').disabled = index === 0; $('#next').disabled = index === steps.length - 1;
  document.querySelectorAll('.step-tab').forEach(tab => {
    const active = Number(tab.dataset.step) === index;
    tab.classList.toggle('active', active);
    if (active) tab.setAttribute('aria-current', 'step'); else tab.removeAttribute('aria-current');
  });
  renderDemo();
}
document.querySelectorAll('[data-page]').forEach(button => button.addEventListener('click', () => { currentPage = button.dataset.page; if (currentStep === 0) loads++; renderDemo(); }));
document.querySelectorAll('.step-tab').forEach(tab => tab.addEventListener('click', () => showStep(Number(tab.dataset.step))));
$('#previous').addEventListener('click', () => showStep(currentStep - 1));
$('#next').addEventListener('click', () => showStep(currentStep + 1));
showStep(0);
