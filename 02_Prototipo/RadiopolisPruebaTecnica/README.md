# Radiopolis | Gestor de eventos

Prototipo de la interfaz web correspondiente a la arquitectura de largo plazo de la prueba técnica de desarrollador de IA,
el objetivo es demostrar la coordinación de eventos, la consolidación de órdenes de pauta (OP), el seguimiento por áreas y el control de cambios. Utiliza exclusivamente datos ficticios y no está destinado a producción.

## 1. Requisitos y ejecución

- Node.js 22 o superior.
- Visual Studio Code o cualquier editor de código.
- Un navegador moderno, como Chrome o Edge.

Descomprimir el proyecto y abrir la carpeta `radiopolis-event-manager` en Visual Studio Code. Verificar la instalación de Node.js y npm desde una terminal:

```powershell
node -v
npm -v
```

Desde la raíz del proyecto, ejecutar:

```powershell
cd frontend
npm run dev
```

Abrir [http://localhost:5173](http://localhost:5173). Para detener el servidor, presionar `Ctrl+C`.

La configuración original del prototipo no requiere `npm install`, conexión a Internet, cuentas de Supabase, acceso a n8n ni credenciales de IA. Vue 3.5.13 está incluido localmente en `frontend/vendor` bajo licencia MIT. Se utiliza un servidor estático de Node.js en lugar de Vite debido a las restricciones de acceso a npm durante la construcción inicial. El servidor escucha únicamente en la interfaz local y no implementa una API de negocio. La navegación y el estado se gestionan con Vue, sin Vue Router ni Pinia en esta versión. Estas simplificaciones no modifican la arquitectura objetivo.

## 2. Alcance y recorrido de demostración

Los nombres de los controles corresponden al recorrido original y pueden variar en la versión local debido a los ajustes de títulos y campos realizados durante el desarrollo.

1. **Panel de control.** Consultar el Festival Gastronómico de Ejemplo, sus dos clientes, las OP90001 y OP90002 y sus doce productos comerciales. El escenario inicial contempla un 50 % de áreas listas y un bloqueo de Técnica, ambos simulados.
2. **Órdenes de pauta y permisos.** Consultar ambas órdenes y cambiar de Pauta a Radio para comprobar la diferencia de visibilidad de los importes. Comercial, Pauta y BTL pueden visualizar los valores económicos en la demostración. Técnica, Radio y Digital no deben verlos en pantalla. Esta restricción visual no constituye seguridad real, puesto que los datos permanecen en el navegador.
3. **Importación independiente.** Iniciar con los datos vacíos desde el panel de control, seleccionar Pauta, ingresar al módulo de importación, elegir OP90001 y simular su extracción y registro. La OP puede permanecer sin evento y aprobarse antes de asociarla, pero su distribución operativa requiere la vinculación. Crear un evento desde Comercial o BTL, regresar a Pauta y confirmar la asociación desde el detalle de la OP. Importar OP90002 y vincularla al mismo evento. El CRM continúa siendo el origen de las órdenes comerciales.
4. **Validación documental.** Adjuntar, si se desea, el PDF original correspondiente de la carpeta `samples`. El flujo original comprueba cabecera, tamaño y huella digital del archivo (SHA-256). La información estructurada proviene de datos de referencia transcritos, no de una extracción real mediante IA. No se conserva el archivo binario y se rechazan archivos distintos de los dos ejemplos admitidos.
5. **Duplicados.** Intentar importar nuevamente una OP original para comprobar que no se genera otro registro idéntico.
6. **Control de versiones.** Restaurar los datos de ejemplo, seleccionar Pauta e importar OP90001 con la opción de revisión hipotética, sin adjuntar un archivo. El escenario cambia de 20 a 30 menciones y conserva los importes declarados para mostrar advertencias de conciliación. Revisar y rechazar la versión o aprobarla mediante confirmación explícita de la advertencia, únicamente como ejercicio de demostración. La versión anterior se conserva. El flujo original redistribuye la información a las seis áreas, sin calcular el impacto por campo. En producción, las discrepancias requerirían revisión autorizada.
7. **Comunicaciones.** Seleccionar Radio, confirmar la recepción de la versión vigente y consultar la acción en el historial. No se envían correos reales.
8. **Actividades y preparación.** Seleccionar Técnica, completar la tarea crítica, confirmar las comunicaciones pendientes y actualizar el estado del área desde el detalle del evento. La confirmación de recepción y la preparación operativa son conceptos distintos.
9. **Restablecimiento.** Utilizar la opción de restauración del ejemplo para repetir el recorrido desde el estado inicial.

## 3. Arquitectura propuesta y alcance implementado

| Componente | Propuesta de corto plazo | Propuesta de largo plazo | Prototipo |
|---|---|---|---|
| Interfaz web | Vue.js, interfaz ligera | Vue.js, aplicación modular | Vue.js con datos ficticios |
| Servidor de aplicaciones | Sin API personalizada, servicios de Supabase y n8n | Node.js y Express | Servidor estático, sin API de negocio |
| Datos e identidad | PostgreSQL y servicios de Supabase | PostgreSQL, autenticación y almacenamiento privado de Supabase | Almacenamiento local del navegador y perfiles simulados |
| Automatización e IA | n8n y extracción estructurada con revisión humana | n8n integrado con el servidor de aplicaciones | Extracción y comunicaciones simuladas |

El evento es la entidad central de coordinación. Una OP puede importarse independientemente y asociarse posteriormente. La regla de que una OP pertenece como máximo a un evento es un supuesto pendiente de validación con Radiopolis. La arquitectura productiva y el modelo relacional se detallan en la propuesta técnica.

## 4. Pruebas unitarias y validación

Desde la carpeta `frontend`, ejecutar:

```powershell
npm test
```

| Caso evaluado | Resultado final informado por el desarrollador |
|---|---|
| Consolidación de eventos, clientes y OP | Aprobado |
| Conciliación financiera | Aprobado |
| Registro independiente y asociación de OP | Aprobado |
| Bloqueos operativos y preparación | Aprobado |
| Detección de modificaciones comerciales | Aprobado |
| **Total** | **5 de 5 aprobadas** |

ChatGPT desarrolló y ejecutó inicialmente las cinco pruebas unitarias. Posteriormente, el desarrollador ajustó colores, campos, títulos y lógica de negocio en su entorno local y confirmó que las cinco pruebas volvieron a finalizar satisfactoriamente.

La ejecución inicial se realizó con Node.js 22.16.0. En esa versión también se comprobaron determinadas interacciones mediante Chromium y carga directa de scripts, debido a una restricción de navegación HTTP del entorno original. Se verificó sintácticamente `server.mjs`. Las pruebas unitarias no acreditan por sí solas la seguridad, la integración productiva ni todas las interacciones del navegador. Se recomienda comprobar el recorrido completo y la persistencia tras recargar la página antes de la demostración.

## 5. Estructura de referencia del proyecto

| Ruta | Descripción |
|---|---|
| `frontend/src/app.js` | Componentes, plantilla Vue y acciones de la interfaz. |
| `frontend/src/data.js` | Datos transcritos y reglas de dominio de la demostración. |
| `frontend/src/service.js` | Adaptador de almacenamiento local (`localStorage`), previsto para su futura sustitución por una API REST. |
| `frontend/src/style.css` | Estilos adaptables de la interfaz. |
| `frontend/tests` | Pruebas unitarias del modelo. |
| `frontend/server.mjs` | Servidor estático de desarrollo. |
| `frontend/vendor` | Dependencias locales y sus licencias. |
| `database/radiopolis_schema.sql` | Diseño inicial de PostgreSQL, no ejecutado ni requerido para iniciar el prototipo. |
| `samples` | PDF ficticios de referencia y enunciado de la prueba. |
| `docs` | Documentación de decisiones, supuestos y pruebas. |
| `AGENTS.md` | Contexto e instrucciones para asistentes de programación. |
| `AI_LOG.md` | Registro actualizado del uso de IA, intervenciones y validación. |

La bitácora formal de entrega en Word, versión 1.4, complementa `AI_LOG.md`. La propuesta técnica y el manual de instalación contienen el diseño arquitectónico y las instrucciones de uso.

## 6. Limitaciones

El prototipo no cuenta con un servidor de aplicaciones de negocio, autenticación corporativa real, políticas de seguridad por fila (RLS), almacenamiento privado real, extracción mediante un modelo de lenguaje, envío real de notificaciones ni auditoría inmutable. Los datos y las acciones se conservan en el navegador y pueden modificarse. No se deben introducir datos reales.

Las tareas, los responsables y los estados operativos son ejemplos simulados. Las fechas de marzo de 2027 pertenecen al escenario de demostración. El esquema SQL no se ha ejecutado y no es necesario para iniciar la aplicación. El alcance original tampoco incluye alertas programadas reales, gestión integral de documentos BTL, reglas de cancelación ni comparación completa del impacto de cambios.

## 7. Solución de problemas

- Si `node` o `npm` no se reconocen, comprobar la instalación de Node.js y abrir una terminal nueva.
- Si el puerto 5173 está ocupado, detener el proceso correspondiente antes de reiniciar el servidor.
- No abrir `index.html` directamente. Utilizar `npm run dev` desde `frontend`.
- Si los datos de ejemplo se han modificado, utilizar la opción de restauración. El almacenamiento local depende del navegador y del origen, por lo que borrar sus datos elimina los cambios guardados.
