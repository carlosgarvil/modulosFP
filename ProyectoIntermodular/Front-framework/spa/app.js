const { createApp } = Vue;
const { createRouter, createWebHashHistory } = VueRouter;

// Cada ruta relaciona una URL con una vista de Vue.
const Home = { template: '<section><h2>Inicio</h2><p>Esta es la vista principal.</p></section>' };
const Tasks = { template: '<section><h2>Tareas</h2><ul><li>Estudiar rutas</li><li>Entender una SPA</li></ul></section>' };

const router = createRouter({
  // El navegador interpreta #/tareas; GitHub Pages sirve el mismo index.html.
  history: createWebHashHistory(),
  routes: [
    { path: '/', component: Home },
    { path: '/tareas', component: Tasks },
  ],
});

// Este estado permanece al cambiar de ruta porque el componente raíz sigue montado.
const app = createApp({ data() { return { note: '' }; } });
app.use(router);
app.mount('#app');
