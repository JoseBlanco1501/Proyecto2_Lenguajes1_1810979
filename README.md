# Proyecto 2 — Mundo Chiquito en Prolog (CI-3661)

- **Asignatura:** CI-3661 — Laboratorio de Lenguajes de Programación I (Sep–Dic 2026)
- **Estudiante:** José Alejandro Blanco (Carnet: `18-10979`)

Herramienta en SWI-Prolog 9 para el juego de cartas *Duelo de Mostros* que carga y guarda mazos desde archivos, valida las reglas de construcción del catálogo/mazo/mano, encuentra todas las jugadas válidas del conjuro *Mundo Chiquito*, calcula cadenas mínimas de compatibilidad mediante búsqueda en anchura (BFS) y traduce consultas escritas en español mediante una gramática de cláusulas definidas (DCG) propia.

---

## Arquitectura y archivos del proyecto

El sistema está modularizado alrededor del punto de entrada [mundo_chiquito.pl](mundo_chiquito.pl), que declara los hechos dinámicos (`mostro/4`, `conjuro/1`, `en_mazo/2`, `en_mano/1`), fija la precedencia de los operadores de consulta (`no`, `y`, `o`) y carga los submódulos mediante `ensure_loaded/1`:

| Archivo | Responsabilidad |
| :--- | :--- |
| [mundo_chiquito.pl](mundo_chiquito.pl) | Punto de entrada principal. Declara predicados dinámicos, operadores (`op(900, fy, no)`, `op(950, xfy, y)`, `op(960, xfy, o)`) y carga `nucleo`, `validacion_archivo` y `consultas`. |
| [nucleo.pl](nucleo.pl) | Lógica central de jugadas y búsqueda: `compatibles/2`, `terna/3`, `mundo_chiquito/0`, `puentes/3` y `cadena_minima/3` (BFS con lista de visitados). |
| [validacion_archivo.pl](validacion_archivo.pl) | Persistencia UTF-8 (`cargar_mazo/1`, `guardar_mazo/1`) y validación semántica completa (`errores_mazo/1` con los 8 tipos de error y `mazo_valido/0`). |
| [consultas.pl](consultas.pl) | Evaluación de condiciones lógicas y comparativas (`cartas/2`) y traductor de consultas en español (`leer_consulta/2`) mediante DCG propia estratificada. |
| [mazos/mitakihara.pl](mazos/mitakihara.pl) | Mazo válido de ejemplo provisto por la cátedra (18 cartas en catálogo, 42 en mazo, 2 en mano, 8 ternas). |
| [mazos/invalido_validacion.pl](mazos/invalido_validacion.pl) | Mazo de prueba con exactamente 9 errores que ejercita los 8 tipos de error de `errores_mazo/1`. |
| [mazos/mi_mazo.pl](mazos/mi_mazo.pl) | Mazo propio original (*Cuerpos Celestes*): 10 mostros, 2 conjuros, válido (`errores_mazo([])`) y con 11 ternas válidas. |
| [pruebas_proyecto2.pl](pruebas_proyecto2.pl) | Suite de 20 pruebas públicas (`plunit`) provista por la cátedra. |
| [pruebas.pl](pruebas.pl) | Suite propia de 15 pruebas unitarias (`plunit`) que cubre copias (`B = M`), conjuros, BFS con ciclos y nodos desconectados, los 8 errores de validación, ida y vuelta con átomos con tildes/comillas (`'semilla_de_aflicción'`), `cartas/2`, `leer_consulta/2` y `mazos/mi_mazo.pl`. |
| [DECISIONES.md](DECISIONES.md) | Registro de Decisiones de Arquitectura (ADRs) D1–D6 sobre diseño, negación, DCG, cortes, BFS e intérprete de condiciones. |
| [IA.md](IA.md) | Declaración transparente del uso de herramientas de IA y ejemplos concretos de evaluación y corrección de código. |

---

## Requisitos

- **SWI-Prolog 9** (verificado con `SWI-Prolog version 9.0.4 for x86_64-linux`).
- En Windows con WSL (Windows Subsystem for Linux), anteponer `wsl` a los comandos de `swipl` (por ejemplo, `wsl swipl ...`).

---

## Comandos de uso y pruebas

### 1. Ejecutar las suites de pruebas (`plunit`)

Desde la raíz del repositorio:

```bash
# Suite propia (15 pruebas)
swipl -g run_tests -t halt pruebas.pl

# Suite pública de la cátedra (20 pruebas)
swipl -g run_tests -t halt pruebas_proyecto2.pl
```

Si ejecutas SWI-Prolog desde Windows a través de WSL:

```powershell
wsl swipl -g run_tests -t halt pruebas.pl
wsl swipl -g run_tests -t halt pruebas_proyecto2.pl
```

También se puede verificar la carga limpia y ausencia de advertencias estáticas con `check/0`:

```bash
swipl -g check -t halt mundo_chiquito.pl
```

### 2. Cargar el sistema y realizar consultas interactivas

Iniciar la sesión interactiva cargando el punto de entrada:

```bash
swipl mundo_chiquito.pl
```

(O `wsl swipl mundo_chiquito.pl` en WSL.)

Ejemplos de consultas dentro del intérprete:

```prolog
?- cargar_mazo('mazos/mi_mazo.pl').
true.

?- mazo_valido, errores_mazo(Es).
Es = [].

?- mundo_chiquito.
% Imprime las 11 ternas válidas ordenadas lexicográficamente y sin repetidos.

?- puentes(solaris, ignis, Ps).
Ps = [selene].

?- cadena_minima(solaris, umbra, Cadena).
Cadena = [solaris, selene, ignis, umbra].

?- cartas(nivel > 5 y no atributo = oscuridad, L).
L = [celeste, fenix, ignis, selene, solaris].

?- leer_consulta("cuántas cartas con nivel menor que 5 o atributo divino", Q).
Q = cuantas(nivel<5 o atributo=divino).
```
