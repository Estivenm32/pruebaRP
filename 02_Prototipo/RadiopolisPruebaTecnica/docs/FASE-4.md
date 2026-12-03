# Fase 4 — Prototipo y supuestos
El evento centraliza la operación, pero la OP ingresa de manera independiente. Dos PDF originales sustentan un evento, dos anunciantes, dos órdenes y 12 líneas comerciales. La simulación no representa la operación real de Radiopolis.

## Supuestos adicionales (pendientes)
| ID | Supuesto | Fundamento y justificación | Impacto si es incorrecto |
|---|---|---|---|
| SUP-030 | Fecha de referencia 11/03/2027 y estados iniciales simulados | Mostrar OP emitidas cerca de inicio del evento | Cambiar reloj de referencia y datos del escenario |
| SUP-031 | Pauta importa, Comercial/Pauta aprueban, Comercial/BTL registran eventos | Funciones descritas y necesidad de roles para demo | Ajustar matriz de permisos |
| SUP-032 | Una modificación puede afectar a todas las áreas | Distribución conservadora simplifica demostración; reglas de impacto no conocidas | Implementar clasificación por campo/ítem y destinatario |
| SUP-033 | Un usuario del área modifica sus tareas y estado; BTL puede asignar a otras áreas | Demostrar seguimiento sin inventar jerarquía detallada | Ajustar autorizaciones por cargo y evento |
| SUP-034 | Tareas críticas y confirmaciones pendientes impiden marcar listo | Diferenciar preparación y recepción; reducir riesgo operativo | Configurar criterios de preparación con responsables |

## Decisión de implementación
ADR-016: usar Vue local y servidor estático sin dependencias npm por restricción de red. Alternativa Vite + Router + Pinia en implementación futura. Trade-off: sin HMR ni componentes SFC compilados, pero permite demo offline. No cambia arquitectura productiva.
ADR-017: importación simulada mediante JSON de referencia, validación de PDF opcional y hash. Alternativa LLM real requiere credenciales y backend no exigido; no se afirma que se ejecutó IA en el prototipo.

## Estado de pruebas
- Node: 5 pruebas de dominio aprobadas.
- Chromium: dashboard, aprobación de versión con advertencia, vista financiera Radio y confirmación de recepción verificadas cargando scripts directamente.
- Navegación HTTP impedida por política del navegador del entorno; no se verificó end-to-end sobre localhost ni persistencia real del navegador.
- Pendiente: prueba local del flujo completo con PDF adjunto, asociación independiente, persistencia tras recarga, y seguridad real futura.
