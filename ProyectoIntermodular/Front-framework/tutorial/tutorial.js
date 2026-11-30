// Los fragmentos se muestran como texto: son esquemas para comparar conceptos.
const steps = [
  {
    title: 'Un dato aparece en pantalla',
    description: 'Partimos de un texto. En JS puro elegimos el nodo y escribimos en él. En Vue declaramos qué dato debe mostrarse; su plantilla se encarga de reflejarlo.',
    key: 'Pregunta para clase: si cambia nombre después, ¿qué instrucción actualizará la pantalla?',
    demo: '<label for="demo-name">Nombre</label><input id="demo-name" value="Ada" readonly><output>Hola, <strong>Ada</strong></output><p class="hint">En este paso solo mostramos el valor inicial.</p>',
    js: `<!-- HTML -->
<p id="saludo"></p>

// JavaScript
let nombre = 'Ada';
document.querySelector('#saludo').textContent =
  'Hola, ' + nombre;`,
    vue: `<!-- Plantilla -->
<p>Hola, {{ nombre }}</p>

// Options API
data() {
  return { nombre: 'Ada' }; // estado reactivo
}`,
  },
  {
    title: 'El usuario cambia el dato',
    description: 'Escribe en el campo. En JS puro, el evento lee el input y llama a una función que vuelve a pintar el texto. En Vue, v-model conecta el campo con el dato; al cambiar, Vue actualiza lo que usa ese dato.',
    key: 'La reactividad es la conexión entre los datos y la vista. En el ejemplo de JS puro esa conexión la programamos nosotros con render().',
    demo: '<label for="demo-name">Escribe un nombre</label><input id="demo-name" value="Ada"><output>Hola, <strong id="demo-output">Ada</strong></output><p class="hint">La demostración funciona con JS puro; el código Vue de la derecha muestra la forma equivalente.</p>',
    js: `<!-- HTML -->
<input id="nombre">
<p id="saludo"></p>

let nombre = 'Ada';
function render() {
  document.querySelector('#saludo').textContent =
    'Hola, ' + nombre;
}
document.querySelector('#nombre').addEventListener('input', e => {
  nombre = e.target.value;
  render(); // actualización explícita
});
render();`,
    vue: `<!-- Plantilla -->
<input v-model="nombre">
<p>Hola, {{ nombre }}</p>

data() {
  return { nombre: 'Ada' }; // estado reactivo
}
// Cambia nombre → Vue actualiza el <p>.`,
  },
  {
    title: 'Un dato produce otro',
    description: 'Ahora mostramos también cuántas letras tiene el nombre. En JS puro, render() actualiza ambos lugares. En Vue, una propiedad calculada depende de nombre y se vuelve a calcular cuando cambia.',
    key: 'Una propiedad calculada no duplica el estado: expresa una regla. Si cambia nombre, se actualizan el saludo y el contador.',
    demo: '<label for="demo-name">Escribe un nombre</label><input id="demo-name" value="Ada"><output>Hola, <strong id="demo-output">Ada</strong><br>Longitud: <strong id="demo-length">3</strong></output>',
    js: `<!-- HTML -->
<input id="nombre">
<p id="saludo"></p>
<p id="longitud"></p>

function render() {
  saludo.textContent = 'Hola, ' + nombre;
  longitud.textContent = nombre.length;
}
nombreInput.addEventListener('input', e => {
  nombre = e.target.value;
  render(); // actualizar las dos salidas
});`,
    vue: `<!-- Plantilla -->
<input v-model="nombre">
<p>Hola, {{ nombre }}</p>
<p>Longitud: {{ longitud }}</p>

data() { return { nombre: 'Ada' }; },
computed: {
  longitud() { return this.nombre.length; }
}
// nombre cambia → longitud se recalcula.`,
  },
];

let currentStep = 0;
const title = document.querySelector('#step-title');
const description = document.querySelector('#step-description');
const key = document.querySelector('#step-key');
const demo = document.querySelector('#demo');
const jsCode = document.querySelector('#js-code');
const vueCode = document.querySelector('#vue-code');
const previous = document.querySelector('#previous');
const next = document.querySelector('#next');

function escapeHtml(value) {
  return value.replace(/[&<>"']/g, character => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
  })[character]);
}

// Resaltado pequeño para los fragmentos didácticos de HTML y JavaScript.
// Primero identificamos tokens completos; así no coloreamos dentro de cadenas o comentarios.
function highlightCode(source) {
  const tokens = /<!--[\s\S]*?-->|\/\/[^\n]*|<\/?[a-z][^>]*>|`(?:\\.|[^`])*`|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\b(?:const|let|function|return|if|else|this|true|false|data|computed|addEventListener|querySelector|textContent|value|length)\b|\b\d+\b/g;
  let result = '';
  let position = 0;
  for (const match of source.matchAll(tokens)) {
    result += escapeHtml(source.slice(position, match.index));
    const token = match[0];
    let kind = 'keyword';
    if (token.startsWith('<!--') || token.startsWith('//')) kind = 'comment';
    else if (token.startsWith('<')) kind = 'tag';
    else if (/^[`"']/.test(token)) kind = 'string';
    else if (/^\d/.test(token)) kind = 'number';
    result += `<span class="syntax-${kind}">${escapeHtml(token)}</span>`;
    position = match.index + token.length;
  }
  return result + escapeHtml(source.slice(position));
}

function showStep(index) {
  currentStep = index;
  const step = steps[index];
  document.querySelector('#step-number').textContent = `Paso ${index + 1} de ${steps.length}`;
  title.textContent = step.title;
  description.textContent = step.description;
  key.textContent = step.key;
  demo.innerHTML = step.demo; // Solo insertamos HTML fijo escrito en este archivo.
  jsCode.innerHTML = highlightCode(step.js);
  vueCode.innerHTML = highlightCode(step.vue);
  previous.disabled = index === 0;
  next.disabled = index === steps.length - 1;
  for (const tab of document.querySelectorAll('.step-tab')) {
    const active = Number(tab.dataset.step) === index;
    tab.classList.toggle('active', active);
    if (active) tab.setAttribute('aria-current', 'step');
    else tab.removeAttribute('aria-current');
  }
  const input = demo.querySelector('#demo-name');
  if (!input.readOnly) {
    input.addEventListener('input', () => {
      demo.querySelector('#demo-output').textContent = input.value;
      const length = demo.querySelector('#demo-length');
      if (length) length.textContent = String(input.value.length);
    });
  }
}

document.querySelectorAll('.step-tab').forEach(tab => {
  tab.addEventListener('click', () => showStep(Number(tab.dataset.step)));
});
previous.addEventListener('click', () => showStep(currentStep - 1));
next.addEventListener('click', () => showStep(currentStep + 1));
showStep(0);
