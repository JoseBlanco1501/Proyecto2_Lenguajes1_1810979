:- encoding(utf8).

% Base de conocimiento dinámica (declarada también en mundo_chiquito.pl)
:- dynamic mostro/4.

% Operadores para condiciones de consulta (sección 3.5a)
:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

%% ============================================================================
%% 3.5(a) Evaluación de condiciones sobre el catálogo: cartas/2
%% ============================================================================

%! cartas(+Cond, -L) is det.
%
%  Unifica L con la lista ordenada y sin repetidos de los nombres de los
%  mostros del catálogo que satisfacen la condición Cond.
cartas(Cond, L) :-
    findall(Nombre,
            (   mostro(Nombre, Nivel, Atributo, Poder),
                cumple_condicion(Cond, Nivel, Atributo, Poder)
            ),
            L0),
    sort(L0, L).

%! cumple_condicion(+Cond, +Nivel, +Atributo, +Poder) is semidet.
%
%  Tiene éxito si las características Nivel, Atributo y Poder de un mostro
%  satisfacen la condición Cond. Falla limpiamente ante comparaciones
%  inválidas o sin sentido (p. ej. atributo > luz).
cumple_condicion(no C, Nivel, Atributo, Poder) :-
    \+ cumple_condicion(C, Nivel, Atributo, Poder).
cumple_condicion(C1 y C2, Nivel, Atributo, Poder) :-
    cumple_condicion(C1, Nivel, Atributo, Poder),
    cumple_condicion(C2, Nivel, Atributo, Poder).
cumple_condicion(C1 o C2, Nivel, Atributo, Poder) :-
    (   cumple_condicion(C1, Nivel, Atributo, Poder)
    ;   cumple_condicion(C2, Nivel, Atributo, Poder)
    ).
cumple_condicion(Cond, Nivel, Atributo, Poder) :-
    compound(Cond),
    Cond =.. [Op, Car, Valor],
    caracteristica_valor(Car, Nivel, Atributo, Poder, ValorMostro),
    comparar_valores(Op, ValorMostro, Valor).

%! caracteristica_valor(+Car, +Nivel, +Atributo, +Poder, -Valor) is semidet.
%
%  Extrae el valor de la característica Car de un mostro.
caracteristica_valor(nivel,    Nivel, _,        _,     Nivel).
caracteristica_valor(atributo, _,     Atributo, _,     Atributo).
caracteristica_valor(poder,    _,     _,        Poder, Poder).

%! comparar_valores(+Op, +V1, +V2) is semidet.
%
%  Aplica el operador de comparación Op entre V1 y V2. Para operadores
%  aritméticos (<, >, =<, >=) exige que ambos operandos sean números,
%  evitando excepciones de tipo (type_error).
comparar_valores(=,  V1, V2) :- V1 = V2.
comparar_valores(\=, V1, V2) :- V1 \= V2.
comparar_valores(<,  V1, V2) :- number(V1), number(V2), V1 < V2.
comparar_valores(>,  V1, V2) :- number(V1), number(V2), V1 > V2.
comparar_valores(=<, V1, V2) :- number(V1), number(V2), V1 =< V2.
comparar_valores(>=, V1, V2) :- number(V1), number(V2), V1 >= V2.

%% ============================================================================
%% 3.5(b) Traducción de consultas en español mediante DCG: leer_consulta/2
%% ============================================================================

%! leer_consulta(+Texto, -Consulta) is semidet.
%
%  Reconoce una consulta escrita en español (string o átomo) usando una DCG
%  propia y la traduce a su término Prolog equivalente: ternas/1, puentes/2,
%  cadena/2, cartas/1 o cuantas/1.
leer_consulta(Texto, Consulta) :-
    (   string(Texto)
    ->  true
    ;   atom(Texto)
    ),
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r", " \t\n\r", Partes),
    Partes \= [""],
    palabras_a_tokens(Partes, Tokens),
    phrase(consulta(Consulta), Tokens).

%! palabras_a_tokens(+Partes, -Tokens) is det.
%
%  Convierte cada subcadena en número si representa un valor numérico válido,
%  o en átomo en caso contrario.
palabras_a_tokens([], []).
palabras_a_tokens([P | Ps], [T | Ts]) :-
    (   catch(number_string(N, P), _, fail)
    ->  T = N
    ;   atom_string(T, P)
    ),
    palabras_a_tokens(Ps, Ts).

% --- Gramática DCG de consultas ---
% La gramática está estratificada (disyuncion -> conjuncion -> negacion ->
% cond_simple) para evitar recursión por la izquierda y respetar exactamente
% la precedencia (no > y > o) y asociatividad derecha (xfy) de los operadores.

consulta(ternas(M)) -->
    [ternas, con],
    % Corte verde: la palabra inicial 'ternas' distingue esta cláusula de todas las demás.
    !,
    nombre_carta(M).
consulta(puentes(M, B)) -->
    [puentes, de],
    % Corte verde: la palabra inicial 'puentes' distingue esta cláusula de todas las demás.
    !,
    nombre_carta(M),
    [a],
    nombre_carta(B).
consulta(cadena(X, Y)) -->
    [cadena, de],
    % Corte verde: la palabra inicial 'cadena' distingue esta cláusula de todas las demás.
    !,
    nombre_carta(X),
    [a],
    nombre_carta(Y).
consulta(cartas(Cond)) -->
    [cartas, con],
    % Corte verde: la palabra inicial 'cartas' distingue esta cláusula de todas las demás.
    !,
    condicion(Cond).
consulta(cuantas(Cond)) -->
    palabra_cuantas,
    [cartas, con],
    condicion(Cond).

palabra_cuantas -->
    [cuantas],
    % Corte verde: 'cuantas' y 'cuántas' son tokens distintos y excluyentes.
    !.
palabra_cuantas --> ['cuántas'].

nombre_carta(Nombre) -->
    [Nombre],
    { atom(Nombre) }.

condicion(Cond) -->
    disyuncion(Cond).

disyuncion(Cond) -->
    conjuncion(C1),
    disyuncion_resto(C1, Cond).

disyuncion_resto(C1, C1 o C2) -->
    [o],
    % Corte verde: solo se toma cuando el siguiente token es 'o'; la otra
    % cláusula solo acepta el fin de la lista ([]), siendo excluyentes.
    !,
    disyuncion(C2).
disyuncion_resto(C, C, [], []).

conjuncion(Cond) -->
    negacion(C1),
    conjuncion_resto(C1, Cond).

conjuncion_resto(C1, C1 y C2) -->
    [y],
    % Corte verde: solo se toma cuando el siguiente token es 'y'; las demás
    % cláusulas solo aceptan [] o [o|_], siendo mutuamente excluyentes.
    !,
    conjuncion(C2).
conjuncion_resto(C, C, [], []) :-
    % Corte verde: la entrada restante es [], incompatible con [o|_] de la siguiente cláusula.
    !.
conjuncion_resto(C, C, [o | Resto], [o | Resto]).

negacion(no C) -->
    [no],
    % Corte verde: una condición simple siempre comienza por nivel, atributo o
    % poder (nunca por 'no'), por lo que las dos cláusulas son excluyentes.
    !,
    negacion(C).
negacion(C) -->
    cond_simple(C).

cond_simple(Cond) -->
    [Car],
    { caracteristica_consulta(Car) },
    operador_y_valor(Car, Cond).

operador_y_valor(Car, Car > Val) -->
    [mayor, que],
    % Corte verde: la palabra 'mayor' no puede ser un valor válido en la
    % tercera cláusula, así que no existe otra derivación posible.
    !,
    valor_token(Car, Val).
operador_y_valor(Car, Car < Val) -->
    [menor, que],
    % Corte verde: la palabra 'menor' no puede ser un valor válido en la
    % tercera cláusula, así que no existe otra derivación posible.
    !,
    valor_token(Car, Val).
operador_y_valor(Car, Car = Val) -->
    valor_token(Car, Val).

caracteristica_consulta(nivel).
caracteristica_consulta(atributo).
caracteristica_consulta(poder).

valor_token(nivel, Val) -->
    [Val],
    % Corte verde: el primer argumento (nivel/poder/atributo) hace las cláusulas excluyentes.
    !,
    { number(Val) }.
valor_token(poder, Val) -->
    [Val],
    % Corte verde: el primer argumento (nivel/poder/atributo) hace las cláusulas excluyentes.
    !,
    { number(Val) }.
valor_token(atributo, Val) -->
    [Val],
    { atom(Val), \+ palabra_reservada(Val) }.

palabra_reservada(y).
palabra_reservada(o).
palabra_reservada(no).
palabra_reservada(mayor).
palabra_reservada(menor).
palabra_reservada(que).
