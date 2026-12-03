# Bitácora de inteligencia artificial

**Proyecto:** Radiopolis | Gestor de eventos  
**Prueba técnica:** Desarrollador de IA  
**Referencia documental:** Bitácora de IA, versión 1.4

## 1. Objetivo y herramientas utilizadas

Este registro documenta el uso de inteligencia artificial como apoyo al análisis, la arquitectura, el desarrollo y las pruebas, así como las decisiones y modificaciones realizadas personalmente durante la prueba técnica.

Utilicé ChatGPT para analizar el enunciado, contrastar alternativas, estructurar la arquitectura, revisar documentación y desarrollar código para las pruebas unitarias. También recibí una implementación inicial del prototipo, que adapté en mi entorno local mediante cambios en colores, campos, títulos y lógica de negocio. La implementación final incorpora mi trabajo de revisión y desarrollo y no corresponde únicamente a la propuesta inicial de IA.

Node.js y Chromium/Playwright se utilizaron como herramientas de comprobación técnica, no como herramientas de IA. No se ejecutó un modelo de lenguaje para extraer información de los PDF en el prototipo original ni se utilizó Codex para generar el paquete inicial.

## 2. Intervenciones personales y decisiones

### BIT-001 — Independencia entre eventos y órdenes de pauta

- **Propuesta inicial de IA:** iniciar el flujo con la creación del evento y posteriormente incorporar las OP.
- **Mi intervención:** cuestioné si era obligatorio registrar previamente el evento o si la OP podía ingresar por separado.
- **Decisión y justificación:** adopté un modelo híbrido para evitar imponer una secuencia no confirmada y permitir la planificación anticipada.
- **Resultado:** el evento sigue siendo la entidad central de coordinación y las OP pueden importarse sin evento asociado, con vinculación posterior autorizada.
- **Evidencia:** conversación de planificación, ADR-001 y supuestos SUP-001 a SUP-003. La clave foránea `event_id` admite valores nulos en el diseño propuesto.

### BIT-006 — Trazabilidad de los supuestos

- **Propuesta inicial de IA:** consultar al responsable de Radiopolis para resolver dudas, contemplando también la posibilidad de avanzar con supuestos.
- **Mi intervención:** indiqué que el responsable no estaba disponible y solicité identificar dónde se utilizaba cada supuesto y por qué.
- **Decisión y justificación:** descarté depender de respuestas durante la prueba y exigí documentar el fundamento, la justificación y el impacto de las reglas no confirmadas.
- **Resultado:** registro transversal SUP-001 a SUP-034 en la propuesta técnica.
- **Evidencia:** conversación de planificación y sección de registro de supuestos del documento técnico. Es una corrección del enfoque de planificación, no una modificación de código.

### BIT-007 — Idioma y presentación de la documentación

- **Mi intervención:** solicité que la propuesta técnica se redactara en español y que los diagramas tuvieran una presentación más profesional.
- **Justificación:** mejorar la claridad, la uniformidad documental y la comprensión de las decisiones durante la sustentación.
- **Resultado:** revisión de la redacción y rediseño visual de los diagramas, sin modificar el esquema SQL por esos cambios de presentación.
- **Evidencia:** solicitud realizada durante la revisión documental y diagramas incluidos en la propuesta técnica.

## 3. Modificaciones realizadas en mi entorno local

Después de recibir el prototipo inicial, adapté la implementación de acuerdo con el análisis funcional y arquitectónico desarrollado en la propuesta técnica.

| Identificador | Mi intervención | Criterio aplicado | Referencia de evidencia |
|---|---|---|---|
| BIT-008 | Ajusté los colores de la interfaz. | Mejorar la coherencia visual y la presentación. | Interfaz de la versión local y declaración del desarrollador. |
| BIT-009 | Modifiqué campos y títulos del prototipo. | Adecuar la información y su denominación al contexto del negocio. | Pantallas y componentes de la versión local, según declaración del desarrollador. |
| BIT-010 | Ajusté la lógica de negocio conforme al análisis del documento técnico. | Mantener la coherencia entre el diseño y el comportamiento de la aplicación. | Propuesta técnica y código local, según declaración del desarrollador. |

Los cambios locales se registran a partir de mi propia descripción del trabajo realizado. No se atribuyen archivos, líneas de código ni identificadores de commits específicos que no se hayan comprobado en este registro.

## 4. Revisiones técnicas

Durante el desarrollo también evalué el papel de n8n y Supabase en la solución de corto plazo frente al servidor Node.js/Express de largo plazo, los criterios de asociación de OP mediante puntuaciones configurables, la elección del monolito modular frente a microservicios y la separación de la información financiera. Estas revisiones aportan fundamento a las decisiones, pero no se contabilizan como rechazos de IA cuando no implicaron una modificación.

## 5. Hallazgos adicionales durante el apoyo de IA

| Identificador | Hallazgo y ajuste | Responsable de la revisión |
|---|---|---|
| BIT-002 | Se retiró una afirmación de inconsistencia financiera tras comprobar aritméticamente los subtotales. | Asistente y comprobación técnica. |
| BIT-003 | Se conservó el NIT como dato declarado pendiente de identificar, ya que el documento no demostraba su titularidad. | Asistente y revisión documental. |
| BIT-004 | Se sustituyó temporalmente Vite por Vue local y un servidor estático debido a la restricción de acceso a npm. | Asistente y limitación del entorno. |
| BIT-005 | Se corrigió una expresión inválida en una plantilla Vue después de detectar un error de compilación en la prueba de navegador. | Asistente y comprobación técnica. |

Estos hallazgos corresponden al proceso de apoyo y validación de la versión inicial. No se presentan como correcciones personales del desarrollador.

## 6. Desarrollo y validación de pruebas unitarias

ChatGPT desarrolló y ejecutó inicialmente cinco pruebas unitarias basadas en las reglas de negocio y los criterios de aceptación de la propuesta técnica. Después de realizar mis modificaciones locales, ejecuté nuevamente las cinco pruebas y confirmé que todas finalizaron satisfactoriamente.

| Caso evaluado | Resultado local confirmado |
|---|---|
| Consolidación de eventos, clientes y OP | Aprobado |
| Conciliación financiera | Aprobado |
| Registro independiente y asociación de OP | Aprobado |
| Bloqueos operativos y preparación | Aprobado |
| Detección de modificaciones comerciales | Aprobado |
| **Total** | **5 de 5 aprobadas** |

Comando de ejecución desde `frontend`:

```powershell
npm test
```

Los resultados de la versión local se registran según la confirmación del desarrollador. No sustituyen las pruebas de integración, seguridad o funcionamiento completo de la interfaz en producción.

## 7. Conclusión

Utilicé la inteligencia artificial como herramienta de apoyo, manteniendo la responsabilidad sobre las decisiones técnicas y funcionales. Cuestioné propuestas, establecí criterios de trazabilidad, solicité mejoras documentales y adapté personalmente la interfaz y la lógica de negocio. La ejecución posterior de las pruebas unitarias permitió comprobar las reglas cubiertas por estas en la versión modificada. El registro distingue mis intervenciones de los hallazgos realizados por el asistente para preservar la transparencia del proceso.

La bitácora formal de entrega en Word complementa este registro del repositorio.
