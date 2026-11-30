# JS puro y Vue: la misma lista de tareas

Proyecto para una explicación de **30 minutos** a alumnado que ya conoce el DOM. Las dos versiones tienen los mismos datos iniciales y permiten añadir, completar, filtrar y borrar tareas.

## Abrirlo

Abre `index.html` en el navegador. Empieza por `tutorial/index.html`: tiene tres pasos con explicación y demostración a la izquierda, y fragmentos comparados de JS puro y Vue a la derecha. Después puedes abrir cualquiera de las aplicaciones completas. La versión Vue necesita conexión a Internet para descargar Vue desde un CDN; no requiere instalación ni compilación.

`rutas/index.html` es un segundo tutorial de cuatro pasos sobre páginas HTML, SPA, URL y recarga. `spa/index.html` es una SPA funcional con Vue Router. Usa rutas hash (`#/tareas`) para funcionar al abrir el archivo localmente y al publicarlo en GitHub Pages. Vue y Vue Router se descargan desde CDN.

`api/index.html` cierra la secuencia con cinco pasos: publicar una ruta, pedir datos, mostrarlos, enviar un dato nuevo y consultar una API real. Los cuatro primeros **simulan** la red; el quinto ejecuta `fetch('https://fakestoreapi.com/products?limit=3')` y necesita conexión. Muestra parte del JSON a la izquierda y crea fichas con imagen, título, categoría, precio y descripción debajo del código a la derecha. El código de Express es ilustrativo y está abreviado para centrar la explicación. En el último paso conviene abrir la pestaña **Red** de las herramientas de desarrollo.

GitHub Pages solo aloja los archivos estáticos del cliente. Una API real necesita ejecutarse en otro servidor. Si cliente y API están en orígenes distintos, el backend deberá permitir el origen del cliente mediante CORS; en el ejemplo simulado no hay peticiones reales ni esa configuración.

Para publicarlo en GitHub Pages, sube estos archivos a un repositorio y configura **Settings → Pages → Deploy from a branch → main → /(root)**. Las rutas son relativas, así que también funcionan si Pages sirve el proyecto dentro de `/nombre-del-repositorio/`.

## Guion de 30 minutos

1. **0–4 min:** abre el tutorial y comenta el primer paso: un dato se muestra en HTML.
2. **4–12 min:** paso 2. Escribe en el input y compara la llamada explícita a `render()` con `v-model` y el estado reactivo.
3. **12–19 min:** paso 3. Añade el valor derivado y explica `computed`.
4. **19–26 min:** abre ambas aplicaciones de tareas. Activa «Pendientes» y marca una tarea como hecha: observa el contador y la lista.
5. **26–30 min:** relaciona el ejemplo pequeño con `vanilla/app.js`, `vue/app.js` y `vue/index.html`. Deja el borrado para la lectura en casa.

## La reactividad, paso a paso

Esta versión usa la **Options API** de Vue porque permite ver juntos `data`, `computed` y `methods` sin herramientas de compilación. El [tutorial oficial](https://vuejs.org/tutorial/) permite elegir entre Options API y Composition API; ambas usan el sistema de reactividad de Vue.

1. `data()` devuelve el **estado reactivo**: `tasks`, `newTask` y `filter`. Vue sigue las propiedades que utiliza la plantilla, incluidos los cambios en objetos dentro de `tasks`.
2. La plantilla **declara la relación** entre estado y pantalla: `{{ pendingCount }}` muestra el contador, `v-for` muestra `visibleTasks`, `:class` aplica la clase y `v-if` muestra el mensaje vacío.
3. Una interacción **modifica el estado**: `v-model="task.done"` cambia el valor al marcar una casilla; `addTask()` añade un objeto a `tasks`; `@click="filter = option.value"` cambia el filtro.
4. Vue **detecta el cambio** y actualiza la vista. Si cambia `task.done`, se actualiza `pendingCount`; cuando el filtro es «Pendientes» o «Hechas», también se recalcula `visibleTasks`. El contador, la clase y la lista visible se sincronizan sin llamar a `render()`.

**Demostración en clase:** activa el filtro «Pendientes» y marca una tarea como hecha. Desaparece de esa lista y baja el contador. En `vanilla/app.js` ocurre porque el evento llama a `render()`; en Vue, el cambio de `task.done` desencadena la actualización.

`computed` no es otro lugar donde guardar datos: define valores **derivados** y Vue los mantiene al día según sus dependencias. La actualización del DOM se agrupa y se aplica en el siguiente ciclo; si un programa necesitara leer el DOM ya actualizado inmediatamente después de cambiar el estado, usaría `nextTick()`.

## Correspondencias para revisar en casa

| Necesidad | JavaScript puro | Vue |
| --- | --- | --- |
| Guardar datos | `tasks`, `filter` | `data()` |
| Leer el formulario | `input.value` y `submit` | `v-model` y `@submit.prevent` |
| Mostrar tareas | `createElement()` y `append()` en `render()` | `v-for` en la plantilla |
| Completar | Evento `change`, cambiar `done`, llamar a `render()` | `v-model="task.done"` |
| Filtrar | `visibleTasks()` y `render()` | `computed.visibleTasks` |
| Borrar | Evento `click`, filtrar array, llamar a `render()` | `@click` y `deleteTask()` |

**Idea central:** en ambos casos hay estado y lógica. En JS puro, el programa sincroniza explícitamente el DOM con los datos. En Vue, la plantilla declara cómo se muestra el estado y Vue se encarga de actualizarla.

**Ejercicio opcional:** añade un botón «Borrar completadas» en ambas versiones. Pide al alumnado que identifique qué partes del código necesita tocar en cada caso.

Referencias: [tutorial de Vue](https://vuejs.org/tutorial/), [fundamentos de reactividad](https://vuejs.org/guide/essentials/reactivity-fundamentals.html) y [propiedades calculadas](https://vuejs.org/guide/essentials/computed.html).

Para el segundo tutorial: [rutas en Vue](https://vuejs.org/guide/scaling-up/routing.html), [introducción a Vue Router](https://router.vuejs.org/guide/) y [modos de historial](https://router.vuejs.org/guide/essentials/history-mode.html).
