# Declaración de Uso de Asistentes de Inteligencia Artificial (IA.md)
**Proyecto 2 — Mundo Chiquito en Prolog**  
**CI-3661 — Laboratorio de Lenguajes de Programación I**  
**Estudiante:** José Alejandro Blanco (Carnet: 18-10979)  

---

### 1. Herramientas utilizadas
* **Herramienta:** Gemini.
* **Propósito:** Asistente de consulta técnica para resolver dudas sobre SWI-Prolog 9, depurar advertencias estáticas (`check/0`) y puntos de elección (*choicepoints*), discutir alternativas para búsqueda en anchura y gramáticas DCG sin librerías restringidas, y asistir en la redacción de casos de prueba repetitivos y documentación.

---

### 2. Partes en las que se consultó a la herramienta
* **Depuración de advertencias, cortes y puntos de elección ([mundo_chiquito.pl](mundo_chiquito.pl), [nucleo.pl](nucleo.pl)):**  
  Consultas puntuales para lograr carga limpia sin advertencias en `check/0`, verificar la clasificación de cortes verdes frente a cortes rojos y contrastar la deduplicación y regla de copias en `terna/3` y `mundo_chiquito/0`.
* **Discusión de algoritmos y negación en Prolog ([nucleo.pl](nucleo.pl), [validacion_archivo.pl](validacion_archivo.pl)):**  
  Contraste de alternativas para la representación de la frontera y control de visitados en `cadena_minima/3` (BFS), orden de generadores antes de la negación por falla (`\+`) para evitar *floundering* en `errores_mazo/1`, y serialización UTF-8 en `cargar_mazo/1` y `guardar_mazo/1`.
* **Revisión de la DCG y evaluación de condiciones ([consultas.pl](consultas.pl)):**  
  Discusión sobre cómo estratificar la gramática (`disyuncion` $\to$ `conjuncion` $\to$ `negacion` $\to$ `cond_simple`) para evitar recursión por la izquierda y respetar la precedencia `no > y > o` sin usar librerías prohibidas, además del resguardo de tipos en `comparar_valores/3`.
* **Apoyo en la suite de pruebas ([pruebas.pl](pruebas.pl), [mazos/mi_mazo.pl](mazos/mi_mazo.pl)):**  
  Apoyo en la redacción de plantillas de pruebas `plunit` para cubrir los 8 errores de validación, ida y vuelta de archivos, precedencia en consultas y verificación del conteo de ternas del mazo propio.
* **Formato y estructura de documentación ([DECISIONES.md](DECISIONES.md), [README.md](README.md)):**  
  Apoyo en la maquetación formal del estándar ADR para redactar `DECISIONES.md` a partir de las decisiones de diseño adoptadas y en la revisión de `README.md`.

---

### 3. Ejemplos concretos de sugerencias corregidas o rechazadas

#### Ejemplo 1: Escritura de átomos citados y acentuados en `guardar_mazo/1` (Rechazado y corregido)
* **Sugerencia inicial:**  
  Para guardar los hechos en [validacion_archivo.pl](validacion_archivo.pl), una implementación directa suele formatear cada término con `format(Flujo, '~w.~n', [Hecho])` o `write/2`.
* **Razón del rechazo/corrección:**  
  El mazo de ejemplo [mazos/mitakihara.pl](mazos/mitakihara.pl) define el conjuro `'semilla_de_aflicción'` (líneas 21 y 40), un átomo que requiere comillas simples para ser interpretado correctamente por `read/2`. Usar `~w` habría escrito `conjuro(semilla_de_aflicción).` sin comillas, rompiendo la recarga en `cargar_mazo/1`.
* **Corrección aplicada:**  
  Se descartó `~w` y se usó explícitamente `format(Flujo, '~q.~n', [Hecho])` junto con `[encoding(utf8)]` en `escribir_base_conocimiento/1` ([validacion_archivo.pl:54-70](validacion_archivo.pl#L54-L70)), validado con la prueba `ida_y_vuelta_completo` ([pruebas.pl:171-194](pruebas.pl#L171-L194)).

#### Ejemplo 2: Despacho con `call/N` ante comparaciones sin sentido en `cartas/2` (Rechazado y corregido)
* **Sugerencia inicial:**  
  Al descomponer una condición atómica mediante `Cond =.. [Op, Car, Valor]` en [consultas.pl](consultas.pl), se consideró invocar directamente `call(Op, ValorMostro, Valor)` para ahorrar cláusulas auxiliares.
* **Razón del rechazo/corrección:**  
  Ante una consulta mal tipada pero sintácticamente válida como `cartas(atributo > luz, L)`, ejecutar `luz > luz` en Prolog lanza una excepción `error(type_error(evaluable, luz/0), _)` en lugar de fallar limpiamente por mostro y devolver `L = []`.
* **Corrección aplicada:**  
  Se reemplazó el despacho directo por el predicado `comparar_valores/3` ([consultas.pl:59-64](consultas.pl#L59-L64)), que exige `number(V1), number(V2)` antes de evaluar `<`, `>`, `=<` y `>=`, logrando que `cartas(atributo > luz, L)` devuelva `L = []` sin excepciones ([pruebas.pl:213-214](pruebas.pl#L213-L214)).

#### Ejemplo 3: Librerías DCG prohibidas, recursión por la izquierda y tokens reservados (Rechazado y corregido)
* **Sugerencia inicial:**  
  Para implementar `leer_consulta/2`, las soluciones habituales recurren a `library(dcg/basics)` (`whites//0`, `integer//1`), expresiones regulares o una regla plana recursiva por la izquierda (`disyuncion --> disyuncion, [o], conjuncion`), además de aceptar cualquier átomo como valor de `atributo` sin excluir conectivos ni palabras clave.
* **Razón del rechazo/corrección:**  
  La sección 4 del enunciado prohíbe expresamente `dcg/basics`, `dcg/high_order`, `term_to_atom` y expresiones regulares; la recursión por la izquierda entra en bucle infinito en evaluación descendente sin consumir tokens; y aceptar palabras como `mayor` o `menor` en `valor_token(atributo, Val)` habría convertido los cortes de `operador_y_valor//2` en cortes rojos sobre entradas mal formadas.
* **Corrección aplicada:**  
  Se implementó una tokenización propia (`string_lower/2`, `split_string/4`, `palabras_a_tokens/2`) y una DCG estratificada con factorización derecha ([consultas.pl:98-224](consultas.pl#L98-L224)), incorporando `palabra_reservada/1` para proteger `valor_token(atributo, Val)` y verificando que todos los cortes del proyecto (1 en [nucleo.pl:95](nucleo.pl#L95) y 13 en [consultas.pl](consultas.pl)) sean cortes verdes documentados.
