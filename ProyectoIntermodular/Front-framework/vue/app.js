const { createApp } = Vue;

createApp({
  data() {
    return {
      // data() declara el estado reactivo. Vue detecta cambios en estas propiedades,
      // también dentro de los objetos de tasks (por ejemplo, task.done).
      tasks: [
        { id: 1, text: 'Comparar las dos versiones', done: false },
        { id: 2, text: 'Revisar el código en casa', done: true },
      ],
      nextId: 3,
      newTask: '',
      filter: 'all',
      filters: [
        { value: 'all', label: 'Todas' },
        { value: 'pending', label: 'Pendientes' },
        { value: 'done', label: 'Hechas' },
      ],
    };
  },
  computed: {
    // Son valores derivados: Vue los recalcula cuando cambian sus dependencias.
    // No hay que guardar otro contador ni otra lista que puedan quedar desfasados.
    pendingCount() {
      return this.tasks.filter(task => !task.done).length;
    },
    visibleTasks() {
      if (this.filter === 'pending') return this.tasks.filter(task => !task.done);
      if (this.filter === 'done') return this.tasks.filter(task => task.done);
      return this.tasks;
    },
  },
  methods: {
    addTask() {
      const text = this.newTask.trim();
      if (!text) return;
      this.tasks.push({ id: this.nextId++, text, done: false });
      this.newTask = '';
      this.$refs.taskInput.focus();
      // Flujo: cambia tasks → se recalculan los valores que dependen de tasks
      // → Vue actualiza la plantilla. No llamamos a render() ni tocamos el DOM.
    },
    deleteTask(id) {
      this.tasks = this.tasks.filter(task => task.id !== id);
    },
  },
}).mount('#app');
