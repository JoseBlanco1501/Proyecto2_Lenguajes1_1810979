# Registro de Decisiones de Arquitectura (DECISIONES.md)
**Proyecto 2 — Mundo Chiquito en Prolog**  
**CI-3661 — Laboratorio de Lenguajes de Programación I**  
**Estudiante:** José Alejandro Blanco (Carnet: 18-10979)  

---

## D1. No repetición de ternas y respeto de copias en `mundo_chiquito/0` y `terna/3` (⋆ Obligatoria)
* **Autor:** José Alejandro Blanco (`18-10979`)
* **Contexto:**  
  En [nucleo.pl](nucleo.pl), `terna(M, P, B)` (líneas 41–46) debe modelar las jugadas válidas de *Mundo Chiquito*: `M` es un mostro en la mano (`en_mano(M)`), `P` es un mostro del mazo (`en_mazo(P, _)`) compatible con `M`, y `B` es un mostro del mazo (`en_mazo(B, _)`) compatible con `P`, permitiendo `B = M` solo si `M` también está en el mazo y excluyendo siempre a los conjuros (`conjuro/1`). Por su parte, `mundo_chiquito/0` (líneas 52–59) debe imprimir cada terna `"M P B"`, una por línea, sin duplicados y en orden lexicográfico.
* **Opciones consideradas:**  
  1. *Impresión directa por retroceso (`fail`) y restricción `M \= B`:*  
     Recorrer `terna(M, P, B)` con un ciclo de falla imprimiendo directamente en consola y prohibiendo `M = B`.  
  2. *`compatibles/2` en una sola cláusula determinista + `en_mazo/2` independiente en `terna/3` + `findall/3` con `sort/2` en `mundo_chiquito/0`:*  
     Unificar el conteo de coincidencias en `compatibles/2`, exigir `en_mazo(P, _)` y `en_mazo(B, _)` por separado en `terna/3` y recolectar/ordenar las líneas formateadas antes de imprimir.
* **Decisión:**  
  Se seleccionó la **Opción 2** en [nucleo.pl](nucleo.pl) (líneas 18–66).
* **Consecuencias:**  
  * *Dónde aparecen los duplicados si no se hace nada:* Si `compatibles/2` tuviera tres cláusulas separadas (una por nivel, atributo y poder) o si la base tuviera hechos repetidos en `mostro/4` o `en_mazo/2`, el retroceso generaría varias veces la misma terna `(M, P, B)`. Además, un ciclo con `fail` imprimiría en orden de inserción y con líneas repetidas.
  * *Regla de copias:* Al exigir `compatibles(M, P)` (`M \= P`) y `compatibles(P, B)` (`P \= B`) sobre `en_mazo(P, _)` y `en_mazo(B, _)`, se permite `B = M` cuando `M` también tiene copia en el mazo (como `kyubey` en [mazos/mitakihara.pl](mazos/mitakihara.pl) o `solaris` en [mazos/mi_mazo.pl](mazos/mi_mazo.pl)) y se rechaza cuando solo está en la mano (como `terra` en [mazos/mi_mazo.pl](mazos/mi_mazo.pl)). Los conjuros quedan excluidos porque `compatibles/2` exige `mostro/4`.
  * *Ganancias:* Salida siempre lexicográfica y sin repetidos en `mundo_chiquito/0` (incluyendo cuando no hay ternas, donde imprime cero líneas sin fallar), gracias a `findall/3` y `sort/2` sobre las cadenas `'~w ~w ~w'`.
  * *Pérdidas:* Se materializa la lista de líneas en memoria antes de imprimir; en catálogos masivos convendría deduplicar primero por tuplas `t(M, P, B)` antes de formatear cadenas.

---

## D2. Recolección de errores en `errores_mazo/1`: `findall/3` y negación segura (⋆ Obligatoria)
* **Autor:** José Alejandro Blanco (`18-10979`)
* **Contexto:**  
  En [validacion_archivo.pl](validacion_archivo.pl), `errores_mazo(Es)` (líneas 87–89) debe reportar todos los errores presentes en la base de conocimiento dinámica (`mostro/4`, `conjuro/1`, `en_mazo/2`, `en_mano/1`) en una lista ordenada con `sort/2` usando las ocho estructuras exactas (`copias_invalidas/2`, `repetida_en_mazo/1`, `desconocida/1`, `mano_no_mostro/1`, `duplicada/1`, `nivel_invalido/2`, `poder_invalido/2`, `atributo_invalido/2`).
* **Opciones consideradas:**  
  1. *Ocho llamadas independientes a `findall/3` concatenadas con `append/3` y ordenadas con `sort/2`.*  
  2. *Un predicado no determinista `error_mazo(-Error)` con ocho cláusulas declarativas recolectadas mediante `findall(Error, error_mazo(Error), ErroresBrutos)` y `sort/2`.*
* **Decisión:**  
  Se seleccionó la **Opción 2** en [validacion_archivo.pl](validacion_archivo.pl) (líneas 87–135).
* **Consecuencias:**  
  * *Papel de `findall/3` y la negación (`\+`):* `findall/3` recoge todas las soluciones de las ocho cláusulas en una sola pasada y devuelve `[]` limpiamente cuando el mazo es válido (a diferencia de `setof/3`, que fallaría). `sort/2` elimina testigos duplicados (como los dos hechos que disparan `repetida_en_mazo(mami)` o `duplicada(madoka)` en [mazos/invalido_validacion.pl](mazos/invalido_validacion.pl)) y ordena la lista resultante.
  * *Cuándo la negación sería insegura (floundering):* La negación por falla `\+ Meta` solo es segura cuando sus variables ya están instanciadas. En `desconocida(Nombre)` (líneas 107–109), si `\+ en_catalogo(Nombre)` se evaluara antes que `(en_mazo(Nombre, _) ; en_mano(Nombre))` con `Nombre` libre, Prolog preguntaría *"¿no existe ninguna carta en el catálogo?"* y fallaría globalmente sin reportar cartas como `sayaka`. Análogamente, en `nivel_invalido/2` (líneas 123–125) y `atributo_invalido/2` (líneas 133–135), evaluar `\+ (integer(Nivel), between(1, 12, Nivel))` antes de `mostro/4` haría que `integer(Nivel)` fallara sobre una variable libre y `\+` tuviera éxito vacuo. Por eso todas las reglas instancian primero las variables mediante hechos positivos antes de invocar `\+`.
  * *Ganancias:* Reglas modulares, legibles y sin riesgo de *floundering* ni `type_error` ante valores mal tipados.
  * *Pérdidas:* Si se invocara `error_mazo/1` directamente fuera de `errores_mazo/1`, emitiría testigos repetidos antes de pasar por `sort/2`.

---

## D3. Diseño de la DCG de `leer_consulta/2`: precedencia y recursión por la izquierda (⋆ Obligatoria)
* **Autor:** José Alejandro Blanco (`18-10979`)
* **Contexto:**  
  En [consultas.pl](consultas.pl), `leer_consulta(Texto, Consulta)` (líneas 75–84) debe traducir consultas en español mediante una DCG propia (sin `dcg/basics`, `dcg/high_order`, `term_to_atom` ni expresiones regulares), siendo insensible a mayúsculas, espacios extra y tilde en `cuántas`/`cuantas`, y respetando exactamente los operadores declarados en [mundo_chiquito.pl](mundo_chiquito.pl) (líneas 14–16) y [consultas.pl](consultas.pl) (líneas 7–9): `op(900, fy, no)`, `op(950, xfy, y)` y `op(960, xfy, o)`.
* **Opciones consideradas:**  
  1. *DCG directamente sobre códigos de caracteres (`string_codes/2`) con reglas planas para `o`, `y`, `no`.*  
  2. *Tokenización previa (`string_lower/2`, `split_string/4`, `number_string/2`) + DCG estratificada por precedencia y factorizada por la derecha (`disyuncion` $\to$ `conjuncion` $\to$ `negacion` $\to$ `cond_simple`).*
* **Decisión:**  
  Se seleccionó la **Opción 2** en [consultas.pl](consultas.pl) (líneas 75–224).
* **Consecuencias:**  
  * *Precedencia correcta (`no` > `y` > `o`) y asociatividad `xfy`:* Cada nivel de precedencia corresponde a un no terminal distinto: `disyuncion//1` (menor precedencia, `o`) delega en `conjuncion//1` (`y`), esta en `negacion//1` (`no`) y esta en `cond_simple//1`. La factorización derecha mediante `disyuncion_resto//2` (líneas 149–155) y `conjuncion_resto//2` (líneas 161–170) agrupa naturalmente hacia la derecha (`nivel = 1 o (nivel = 2 o nivel = 3)`), coincidiendo con `xfy`. Además, `conjuncion_resto(C, C, [o | Resto], [o | Resto])` detiene una conjunción sin consumir `o`, devolviéndolo a `disyuncion_resto//2`.
  * *Qué pasa con la recursión por la izquierda:* Como Prolog evalúa las DCGs de forma descendente de izquierda a derecha, una regla como `disyuncion(C1 o C2) --> disyuncion(C1), [o], conjuncion(C2)` llamaría inmediatamente a `disyuncion` sobre la misma lista sin consumir ningún token, entrando en recursión infinita (*stack overflow*). Al factorizar con `disyuncion_resto//2` y `conjuncion_resto//2`, toda llamada recursiva ocurre **después** de consumir `[o]` o `[y]`, garantizando terminación.
  * *Ganancias:* Análisis determinista, terminación garantizada y compatibilidad exacta con `cartas/2`.
  * *Pérdidas:* La separación por espacios asume nombres de cartas de un solo token y sin paréntesis (acorde al enunciado).

---

## D4. Clasificación y evitabilidad de los cortes (`!`) (Opcional)
* **Autor:** José Alejandro Blanco (`18-10979`)
* **Contexto:**  
  La sección 4 del enunciado exige documentar cada corte (`!`) indicando si es verde o rojo y por qué hace falta. El proyecto contiene **14 cortes (`!`)** en total: 1 en [nucleo.pl](nucleo.pl) y 13 en [consultas.pl](consultas.pl) (ninguno en [mundo_chiquito.pl](mundo_chiquito.pl) ni en [validacion_archivo.pl](validacion_archivo.pl)).
* **Opciones consideradas:**  
  1. *Omitir todos los cortes dejando puntos de elección abiertos o reescribir todas las disyunciones con `-> ;`.*  
  2. *Usar únicamente cortes verdes documentados en cláusulas mutuamente excluyentes y cero cortes rojos.*
* **Decisión:**  
  Se seleccionó la **Opción 2**.
* **Consecuencias:**  
  * *Cortes rojos y evitabilidad:* No hay **ningún corte rojo** en el proyecto; los 14 cortes son **verdes**:
    * [nucleo.pl:95](nucleo.pl#L95) (`bfs/4`): la cláusula 1 exige cabeza `[Objetivo | Resto]` y la cláusula 2 exige `Actual \= Objetivo`, siendo mutuamente excluyentes.
    * [consultas.pl](consultas.pl) (13 cortes en las líneas [106](consultas.pl#L106), [111](consultas.pl#L111), [118](consultas.pl#L118), [125](consultas.pl#L125), [135](consultas.pl#L135), [153](consultas.pl#L153), [165](consultas.pl#L165), [169](consultas.pl#L169), [176](consultas.pl#L176), [190](consultas.pl#L190), [196](consultas.pl#L196), [208](consultas.pl#L208), [213](consultas.pl#L213)): discriminan prefijos de tokens o átomos disjuntos; en `operador_y_valor//2` (190, 196), `palabra_reservada/1` (líneas 219–224) impide que `mayor`/`menor` sean aceptados como valor en la tercera cláusula, manteniendo ambos cortes verdes.
  * *Ganancias:* Semántica declarativa intacta (quitar cualquier `!` da el mismo conjunto de respuestas) y cero advertencias de *choicepoints* en las 35 pruebas (`pruebas.pl` y `pruebas_proyecto2.pl`).
  * *Pérdidas:* Los cortes de la DCG asumen modo de entrada instanciado (análisis de texto, no generación inversa); además, los dos cortes de `valor_token//2` (208, 213) podrían evitarse confiando solo en la indexación de primer argumento.

---

## D5. Frontera en `cadena_minima/3` (BFS) y garantía de terminación (Opcional)
* **Autor:** José Alejandro Blanco (`18-10979`)
* **Contexto:**  
  En [nucleo.pl](nucleo.pl), `cadena_minima(X, Y, Cadena)` (líneas 86–112) debe calcular el camino más corto entre mostros del catálogo mediante búsqueda en anchura, retornar `[X]` cuando `X = Y`, fallar si no hay camino y terminar siempre incluso con ciclos.
* **Opciones consideradas:**  
  1. *Cola por diferencia (`H-T`) con caminos en orden directo y tabla asociativa de visitados.*  
  2. *Cola FIFO como lista de caminos invertidos `[Actual | Resto]` + lista de visitados (`bfs(Frontera, Objetivo, Visitados, Cadena)`).*
* **Decisión:**  
  Se seleccionó la **Opción 2** en [nucleo.pl](nucleo.pl) (líneas 86–112).
* **Consecuencias:**  
  * *Terminación:* El catálogo `mostro/4` es finito (de tamaño $N$). En cada expansión de `bfs/4`, solo se agregan vecinos `Sig` que cumplen `\+ memberchk(Sig, Visitados)` (línea 101), deduplicados con `sort(Sigs0, Sigs)` e incorporados de inmediato a `NuevosVisitados` (línea 107). Por tanto, entran a lo sumo $N$ caminos a la frontera y, como cada paso desencola uno, la búsqueda termina en a lo sumo $N$ iteraciones: o halla `Objetivo` con longitud mínima o `Frontera` se vacía y falla limpiamente.
  * *Ganancias:* Extensión de caminos en $O(1)$ al invertir solo al final con `reverse/2` y código directo sin estructuras auxiliares pesadas.
  * *Pérdidas:* `append/3` al encolar y `memberchk/2` sobre `Visitados` son lineales, por lo que para catálogos de miles de cartas convendría usar colas por diferencia y árboles balanceados (`library(assoc)`).

---

## D6. Evaluación de condiciones en `cartas/2` y comparaciones sin sentido (Opcional)
* **Autor:** José Alejandro Blanco (`18-10979`)
* **Contexto:**  
  En [consultas.pl](consultas.pl), `cartas(Cond, L)` (líneas 19–64) evalúa condiciones formadas por `no`, `y`, `o` y comparaciones `Car Op Valor` (`=`, `\=`, `<`, `>`, `=<`, `>=`), debiendo manejar comparaciones inválidas como `atributo > luz` sin abortar con excepciones.
* **Opciones consideradas:**  
  1. *Traducción directa con `=..` y ejecución mediante `call(Op, ValorMostro, Valor)`.*  
  2. *Intérprete recursivo `cumple_condicion/4` + `=..` controlado en hojas + validación de tipo en `comparar_valores/3`.*
* **Decisión:**  
  Se seleccionó la **Opción 2** en [consultas.pl](consultas.pl) (líneas 32–64).
* **Consecuencias:**  
  * *Comparaciones sin sentido:* `cumple_condicion/4` descompone la comparación atómica con `Cond =.. [Op, Car, Valor]`, extrae el campo del mostro mediante `caracteristica_valor/5` y delega en `comparar_valores/3` (líneas 59–64). Mientras `=` y `\=` aceptan cualquier término, `<`, `>`, `=<` y `>=` exigen explícitamente `number(V1), number(V2)` antes de la comparación numérica; así, `atributo > luz` falla limpiamente sin disparar `type_error` y `cartas(atributo > luz, L)` devuelve `L = []` (probado en [pruebas.pl:213-214](pruebas.pl#L213-L214)).
  * *Ganancias:* Evita `call/N` sobre expresiones arbitrarias y evita duplicar reglas por cada operador.
  * *Pérdidas:* Dentro de una negación (como `no (atributo > luz)`), la hoja falla por mostro y la negación resulta verdadera; si se quisiera rechazar estáticamente, bastaría añadir un validador previo antes de `findall/3`.
