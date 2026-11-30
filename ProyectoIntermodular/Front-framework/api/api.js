// Los dos bloques son esquemas didácticos. La demostración de esta página
// simula la petición para funcionar en GitHub Pages, sin un servidor propio.
const steps = [
  {
    title: 'El backend publica una ruta',
    description: 'El servidor escucha una dirección y un método HTTP. Aquí GET /api/tareas significa «devuélveme las tareas». La API devuelve datos JSON, no la interfaz HTML.',
    key: 'Publicar una API significa tener un servidor disponible con rutas documentadas que aceptan peticiones y devuelven respuestas.',
    request: 'GET https://api.ejemplo.test/api/tareas',
    backend: `// Ejemplo con Express (servidor)
app.get('/api/tareas', (req, res) => {
  res.json([{ id: 1, texto: 'Estudiar API' }]);
});`,
    client: `// El cliente conoce la URL pública:
const url = 'https://api.ejemplo.test/api/tareas';
// En el siguiente paso hará la petición.`,
  },
  {
    title: 'El cliente hace una petición',
    description: 'El navegador usa fetch() para pedir los datos. La respuesta llega más tarde; por eso usamos await. Pulsa el botón y observa la respuesta simulada.',
    key: 'La petición viaja del navegador al servidor. El backend decide cómo responder según el método y la ruta.',
    request: 'GET https://api.ejemplo.test/api/tareas',
    backend: `app.get('/api/tareas', (req, res) => {
  res.json([{ id: 1, texto: 'Estudiar API' }]);
});`,
    client: `const respuesta = await fetch(
  'https://api.ejemplo.test/api/tareas'
);
if (!respuesta.ok) throw new Error('Error HTTP');
const tareas = await respuesta.json();`,
  },
  {
    title: 'El cliente muestra los datos',
    description: 'JSON es un formato de datos. El cliente lo convierte en objetos JavaScript y decide cómo representarlos. La misma API podría servir a una web, una app móvil u otro cliente.',
    key: 'La API entrega datos; la interfaz decide cómo mostrarlos. La respuesta puede ser correcta aunque la pantalla todavía no haya cambiado.',
    request: 'GET https://api.ejemplo.test/api/tareas',
    backend: `res.json([
  { id: 1, texto: 'Estudiar API' }
]);`,
    client: `const tareas = await respuesta.json();

// JS puro: crear elementos en el DOM.
// Vue: asignar tareas a estado reactivo.
this.tareas = tareas;
// La plantilla muestra la nueva lista.`,
  },
  {
    title: 'El cliente también envía datos',
    description: 'Para crear una tarea, el cliente envía POST /api/tareas con un cuerpo JSON. El servidor valida y guarda los datos, y confirma la creación con HTTP 201. Escribe una tarea y prueba.',
    key: 'GET consulta; POST crea. La API define qué espera recibir y qué devuelve. En una aplicación real habría que gestionar errores y permisos.',
    request: 'POST https://api.ejemplo.test/api/tareas',
    backend: `app.post('/api/tareas', (req, res) => {
  const texto = req.body.texto;
  // Validar y guardar en una base de datos...
  res.status(201).json({ id: 2, texto });
});`,
    client: `const respuesta = await fetch('https://api.ejemplo.test/api/tareas', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ texto: nuevaTarea })
});
const creada = await respuesta.json();`,
  },
  {
    title: 'Ahora, una API de verdad',
    description: 'Pulsa el botón: el navegador hará un GET real a Fake Store API. Verás el estado HTTP y parte del JSON aquí; debajo del código, tres fichas creadas con los productos recibidos. Esta vez la respuesta llega de un servidor externo y puede tardar o fallar.',
    key: 'Abre las herramientas de desarrollo → Red. Busca /products?limit=3 y compara Petición, Respuesta y lo que aparece en pantalla.',
    request: 'GET https://fakestoreapi.com/products?limit=3',
    backend: `// API pública de terceros: no vemos su servidor.
// Su contrato ofrece GET /products?limit=3.
// Responde con productos: id, title, price...`,
    client: `const respuesta = await fetch(
  'https://fakestoreapi.com/products?limit=3'
);
if (!respuesta.ok) throw new Error('Error HTTP');
const productos = await respuesta.json();
// Crear fichas con image, title, price...`,
  },
];

let currentStep = 0;
const $ = selector => document.querySelector(selector);
const escapeHtml = value => value.replace(/[&<>"']/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
function highlight(source) {
  const tokens = /\/\/[^\n]*|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\b(?:const|let|function|return|if|throw|new|await|this|app|res|fetch|JSON)\b|\b\d+\b/g;
  let output = '', last = 0;
  for (const match of source.matchAll(tokens)) {
    output += escapeHtml(source.slice(last, match.index));
    const token = match[0];
    const kind = token.startsWith('//') ? 'comment' : /^["']/.test(token) ? 'string' : /^\d/.test(token) ? 'number' : 'keyword';
    output += `<span class="syntax-${kind}">${escapeHtml(token)}</span>`;
    last = match.index + token.length;
  }
  return output + escapeHtml(source.slice(last));
}
function highlightPython(source) {
  const tokens = /#[^\n]*|'(?:\\.|[^'\\])*'|\b(?:from|import|def|if|return)\b|\b\d+\b/g;
  let output = '', last = 0;
  for (const match of source.matchAll(tokens)) {
    output += escapeHtml(source.slice(last, match.index));
    const token = match[0];
    const kind = token.startsWith('#') ? 'comment' : token.startsWith("'") ? 'string' : /^\d/.test(token) ? 'number' : 'keyword';
    output += `<span class="syntax-${kind}">${escapeHtml(token)}</span>`;
    last = match.index + token.length;
  }
  return output + escapeHtml(source.slice(last));
}
document.querySelectorAll('.django-code').forEach(code => {
  code.innerHTML = highlightPython(code.textContent);
});
const djangoTasks = [{ id: 1, texto: 'Estudiar API' }];
function renderDjangoRows() {
  const rows = djangoTasks.map(task => {
    const row = document.createElement('tr');
    const id = document.createElement('td');
    const texto = document.createElement('td');
    id.textContent = task.id;
    texto.textContent = task.texto;
    row.append(id, texto);
    return row;
  });
  $('#django-rows').replaceChildren(...rows);
}
function showDjangoResponse(status, data) {
  $('#django-response').textContent = `${status}\n${JSON.stringify(data, null, 2)}`;
}
$('#django-get').addEventListener('click', () => {
  showDjangoResponse('200 OK', djangoTasks);
});
$('#django-form').addEventListener('submit', event => {
  event.preventDefault();
  const input = $('#django-task');
  const texto = input.value.trim();
  if (!texto) {
    showDjangoResponse('400 Bad Request', { error: 'Falta el texto' });
    input.focus();
    return;
  }
  const task = { id: djangoTasks.at(-1).id + 1, texto };
  djangoTasks.push(task);
  renderDjangoRows();
  showDjangoResponse('201 Created', task);
  input.value = '';
});
renderDjangoRows();
function showStep(index) {
  currentStep = index;
  const step = steps[index];
  $('#step-number').textContent = `Paso ${index + 1} de ${steps.length}`;
  $('#step-title').textContent = step.title;
  $('#step-description').textContent = step.description;
  $('#step-key').textContent = step.key;
  $('#request-line').textContent = step.request;
  $('#backend-code').innerHTML = highlight(step.backend);
  $('#client-code').innerHTML = highlight(step.client);
  $('#response').textContent = 'Esperando petición…';
  $('#screen').textContent = '';
  $('#task-input').hidden = index !== 3;
  $('#products-panel').hidden = index !== 4;
  $('#products').replaceChildren();
  $('#run-demo').textContent = index === 4 ? 'Consultar API real' : 'Enviar petición simulada';
  $('#previous').disabled = index === 0;
  $('#next').disabled = index === steps.length - 1;
  document.querySelectorAll('.step-tab').forEach(tab => {
    const active = Number(tab.dataset.step) === index;
    tab.classList.toggle('active', active);
    if (active) tab.setAttribute('aria-current', 'step'); else tab.removeAttribute('aria-current');
  });
}
$('#run-demo').addEventListener('click', async () => {
  if (currentStep === 4) {
    const requestedStep = currentStep;
    const button = $('#run-demo');
    button.disabled = true;
    $('#response').textContent = 'Consultando Fake Store API…';
    $('#screen').textContent = '';
    try {
      const respuesta = await fetch('https://fakestoreapi.com/products?limit=3');
      if (!respuesta.ok) throw new Error(`HTTP ${respuesta.status}`);
      const productos = await respuesta.json();
      if (!Array.isArray(productos)) throw new Error('La respuesta no es una lista de productos');
      if (currentStep !== requestedStep) return;
      $('#response').textContent = `${respuesta.status} ${respuesta.statusText || 'OK'}\n${JSON.stringify(productos.slice(0, 2).map(({ id, title, price }) => ({ id, title, price })), null, 2)}`;
      const cards = document.createDocumentFragment();
      for (const producto of productos.slice(0, 3)) {
        const card = document.createElement('article');
        card.className = 'product-card';
        const picture = document.createElement('img');
        picture.src = producto.image;
        picture.alt = producto.title;
        picture.loading = 'lazy';
        const category = document.createElement('p');
        category.className = 'category';
        category.textContent = producto.category;
        const title = document.createElement('h4');
        title.textContent = producto.title;
        const price = document.createElement('p');
        price.className = 'price';
        price.textContent = `$${producto.price}`;
        const description = document.createElement('p');
        description.className = 'description';
        description.textContent = producto.description;
        card.append(picture, category, title, price, description);
        cards.append(card);
      }
      $('#products').replaceChildren(cards);
      $('#screen').textContent = 'Los datos recibidos se muestran como fichas debajo del código →';
    } catch (error) {
      if (currentStep === requestedStep) $('#response').textContent = `No se pudo consultar la API: ${error.message}. Comprueba la conexión e inténtalo de nuevo.`;
    } finally {
      button.disabled = false;
    }
    return;
  }
  if (currentStep === 3) {
    const texto = $('#task-input').value.trim();
    if (!texto) { $('#response').textContent = '400 Bad Request: falta el texto'; return; }
    $('#response').textContent = `201 Created\n${JSON.stringify({ id: 2, texto }, null, 2)}`;
    $('#screen').textContent = `Tarea creada: ${texto}`;
  } else {
    $('#response').textContent = `200 OK\n${JSON.stringify([{ id: 1, texto: 'Estudiar API' }], null, 2)}`;
    $('#screen').textContent = currentStep >= 2 ? 'En pantalla: Estudiar API' : 'El cliente ya tiene los datos; aún no los muestra.';
  }
});
document.querySelectorAll('.step-tab').forEach(tab => tab.addEventListener('click', () => showStep(Number(tab.dataset.step))));
$('#previous').addEventListener('click', () => showStep(currentStep - 1));
$('#next').addEventListener('click', () => showStep(currentStep + 1));
showStep(0);
