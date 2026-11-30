// Los datos son independientes de los elementos HTML.
let tasks = [
  { id: 1, text: 'Comparar las dos versiones', done: false },
  { id: 2, text: 'Revisar el código en casa', done: true },
];
let nextId = 3;
let filter = 'all';

const form = document.querySelector('#add-form');
const input = document.querySelector('#new-task');
const list = document.querySelector('#tasks');
const counter = document.querySelector('#counter');
const empty = document.querySelector('#empty');
const filterButtons = document.querySelectorAll('[data-filter]');

function visibleTasks() {
  if (filter === 'pending') return tasks.filter(task => !task.done);
  if (filter === 'done') return tasks.filter(task => task.done);
  return tasks;
}

// Aquí hacemos a mano lo que Vue hará al cambiar el estado.
function render() {
  const visible = visibleTasks();
  const pending = tasks.filter(task => !task.done).length;
  counter.textContent = `${pending} pendiente${pending === 1 ? '' : 's'} de ${tasks.length}`;
  list.replaceChildren();
  empty.hidden = visible.length !== 0;

  for (const task of visible) {
    const item = document.createElement('li');
    item.className = `task${task.done ? ' done' : ''}`;

    const label = document.createElement('label');
    const checkbox = document.createElement('input');
    checkbox.type = 'checkbox';
    checkbox.checked = task.done;
    checkbox.addEventListener('change', () => {
      task.done = checkbox.checked;
      render(); // Los datos cambiaron: actualizamos la pantalla explícitamente.
    });
    const text = document.createElement('span');
    text.textContent = task.text; // textContent evita interpretar la entrada como HTML.
    label.append(checkbox, text);

    const deleteButton = document.createElement('button');
    deleteButton.type = 'button';
    deleteButton.className = 'delete';
    deleteButton.textContent = 'Borrar';
    deleteButton.setAttribute('aria-label', `Borrar ${task.text}`);
    deleteButton.addEventListener('click', () => {
      tasks = tasks.filter(current => current.id !== task.id);
      render();
    });

    item.append(label, deleteButton);
    list.append(item);
  }

  for (const button of filterButtons) {
    const active = button.dataset.filter === filter;
    button.classList.toggle('active', active);
    button.setAttribute('aria-pressed', String(active));
  }
}

form.addEventListener('submit', event => {
  event.preventDefault();
  const text = input.value.trim();
  if (!text) return;
  tasks.push({ id: nextId++, text, done: false });
  input.value = '';
  input.focus();
  render();
});

for (const button of filterButtons) {
  button.addEventListener('click', () => {
    filter = button.dataset.filter;
    render();
  });
}

render();
