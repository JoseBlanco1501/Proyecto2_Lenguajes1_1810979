% Pruebas unitarias adicionales del Proyecto 2 (CI-3661, Sep–Dic 2026).
% Ejecutar con:
%     swipl -g run_tests -t halt pruebas.pl

:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

%% Auxiliar para verificar que cada par consecutivo de una cadena es compatible.
cadena_valida([_]).
cadena_valida([A, B | Resto]) :-
    compatibles(A, B),
    cadena_valida([B | Resto]).

%% Auxiliar para capturar la salida de mundo_chiquito/0 como lista de líneas.
lineas_mundo_chiquito(Lineas) :-
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "", Crudas),
    exclude(==(""), Crudas, Lineas).

% =============================================================================
% 1. Mazo propio (mazos/mi_mazo.pl)
% =============================================================================
:- begin_tests(mazo_propio, [setup(cargar_mazo('mazos/mi_mazo.pl'))]).

%% Verifica que mazos/mi_mazo.pl pasa todas las reglas de validación.
test(mazo_propio_valido) :-
    errores_mazo(Es),
    Es == [],
    mazo_valido.

%% Verifica que el mazo propio produce al menos 6 ternas (11 en total)
%% y que mundo_chiquito/0 las imprime ordenadas y sin duplicados.
test(mazo_propio_ternas_minimas) :-
    findall(M-P-B, terna(M, P, B), Crudas),
    sort(Crudas, Unicas),
    length(Unicas, Cant),
    Cant >= 6,
    Cant =:= 11,
    lineas_mundo_chiquito(Lineas),
    msort(Lineas, Ordenadas),
    sort(Lineas, SinRep),
    Lineas == Ordenadas,
    Lineas == SinRep,
    length(Lineas, 11).

%% Verifica la regla de copias entre mano y mazo, y exclusión de conjuros.
test(mazo_propio_copias_y_conjuros) :-
    % solaris está en mano y en mazo: se permite B = M
    once(terna(solaris, selene, solaris)),
    % terra está en mano pero NO en mazo: B = aether válido, B = terra inválido
    once(terna(terra, ventus, aether)),
    \+ terna(terra, ventus, terra),
    % Los conjuros nunca forman parte de una terna
    \+ terna(mundo_chiquito, _, _),
    \+ terna(_, mundo_chiquito, _),
    \+ terna(_, _, mundo_chiquito).

:- end_tests(mazo_propio).

% =============================================================================
% 2. Núcleo (compatibles/2, puentes/3, mundo_chiquito/0)
% =============================================================================
:- begin_tests(nucleo_detallado, [setup(cargar_mazo('mazos/mitakihara.pl'))]).

%% Verifica compatibles/2: exactamente 1 atributo compartido, irreflexiva, simétrica.
test(compatibles_reglas) :-
    % Comparten exactamente 1 característica (atributo luz / nivel 6)
    once(compatibles(madoka, mami)),
    once(compatibles(mami, madoka)),
    once(compatibles(sayaka, kyoko)),
    % Irreflexiva: un mostro nunca es compatible consigo mismo
    \+ compatibles(madoka, madoka),
    % 0 características en común
    \+ compatibles(madoka, homura),
    % 2 características en común (nivel 7 y oscuridad): NO compatibles
    \+ compatibles(homura, elsa_maria),
    % Generación con variable libre
    findall(X, compatibles(madoka, X), CompatMadoka),
    sort(CompatMadoka, Ord),
    memberchk(mami, Ord),
    memberchk(oktavia, Ord).

%% Verifica puentes/3 con resultado no vacío, orden y caso vacío.
test(puentes_casos) :-
    puentes(madoka, homura, Ps1),
    Ps1 == [mami],
    puentes(madoka, walpurgis, Ps2),
    Ps2 == [].

%% Verifica puentes/3 y mundo_chiquito/0 con mazos/mi_mazo.pl.
test(puentes_mi_mazo) :-
    cargar_mazo('mazos/mi_mazo.pl'),
    puentes(solaris, ignis, Ps),
    Ps == [selene],
    puentes(celeste, solaris, PsVacio),
    PsVacio == [].

:- end_tests(nucleo_detallado).

% =============================================================================
% 3. Búsqueda en anchura (cadena_minima/3)
% =============================================================================
:- begin_tests(busqueda_detallada, [setup(cargar_mazo('mazos/mi_mazo.pl'))]).

%% Verifica caso base trivial X = Y.
test(cadena_trivial) :-
    cadena_minima(celeste, celeste, C),
    C == [celeste].

%% Verifica camino más corto en grafo con ciclos (solaris <-> selene <-> ignis -> umbra).
test(cadena_multipaso_con_ciclos, [nondet]) :-
    cadena_minima(solaris, umbra, C),
    C == [solaris, selene, ignis, umbra],
    cadena_valida(C).

%% Verifica fallo y terminación cuando no hay camino (componente desconectada).
test(cadena_desconectado_falla, [fail]) :-
    cadena_minima(solaris, celeste, _).

:- end_tests(busqueda_detallada).

% =============================================================================
% 4. Validación (errores_mazo/1 y mazo_valido/0)
% =============================================================================
:- begin_tests(validacion_completa).

%% Verifica los 8 tipos de error usando mazos/invalido_validacion.pl.
test(ocho_tipos_errores_invalido) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mazo_valido,
    errores_mazo(E),
    msort(E, EOrd),
    sort(E, EUnic),
    E == EOrd,
    E == EUnic,
    E == [
        desconocida(sayaka),
        duplicada(madoka),
        mano_no_mostro(contrato),
        repetida_en_mazo(mami),
        atributo_invalido(homura, tiempo),
        copias_invalidas(homura, 0),
        copias_invalidas(kyubey, 4),
        nivel_invalido(walpurgis, 13),
        poder_invalido(kyubey, 75)
    ].

%% Verifica casos límite de validación (nivel 0, poder negativo, duplicado mostro/conjuro, desconocida en mano).
test(errores_borde_dinamicos, [cleanup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    assertz(user:mostro(borde_niv, 0, luz, 100)),
    assertz(user:mostro(borde_pod, 4, agua, -50)),
    assertz(user:conjuro(madoka)),
    assertz(user:en_mano(carta_fantasma)),
    errores_mazo(E),
    memberchk(nivel_invalido(borde_niv, 0), E),
    memberchk(poder_invalido(borde_pod, -50), E),
    memberchk(duplicada(madoka), E),
    memberchk(desconocida(carta_fantasma), E),
    \+ mazo_valido.

:- end_tests(validacion_completa).

% =============================================================================
% 5. Archivo de mazo (guardar_mazo/1 y cargar_mazo/1)
% =============================================================================
:- begin_tests(archivo_detallado, [setup(cargar_mazo('mazos/mitakihara.pl'))]).

%% Verifica ida y vuelta completa incluyendo átomos con comillas y tildes.
test(ida_y_vuelta_completo) :-
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), M1), msort(M1, SM1),
    findall(conjuro(N), conjuro(N), C1), msort(C1, SC1),
    findall(en_mazo(N, K), en_mazo(N, K), D1), msort(D1, SD1),
    findall(en_mano(N), en_mano(N), H1), msort(H1, SH1),
    tmp_file(mazo_prueba, Archivo),
    setup_call_cleanup(
        true,
        ( guardar_mazo(Archivo),
          cargar_mazo(Archivo),
          findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), M2), msort(M2, SM2),
          findall(conjuro(N), conjuro(N), C2), msort(C2, SC2),
          findall(en_mazo(N, K), en_mazo(N, K), D2), msort(D2, SD2),
          findall(en_mano(N), en_mano(N), H2), msort(H2, SH2),
          SM1 == SM2,
          SC1 == SC2,
          SD1 == SD2,
          SH1 == SH2,
          memberchk(conjuro('semilla_de_aflicción'), SC2),
          memberchk(en_mazo('semilla_de_aflicción', 2), SD2),
          mazo_valido
        ),
        ( exists_file(Archivo) -> delete_file(Archivo) ; true )
    ).

:- end_tests(archivo_detallado).

% =============================================================================
% 6. Consultas (cartas/2 y leer_consulta/2 con DCG)
% =============================================================================
:- begin_tests(consultas_detalladas, [setup(cargar_mazo('mazos/mitakihara.pl'))]).

%% Verifica operadores de comparación, lógicos y comparación sin sentido (atributo > luz).
test(cartas_operadores_y_sin_sentido) :-
    cartas(nivel =< 3, L1),
    L1 == [kyubey, nagisa],
    cartas(poder >= 2500, L2),
    L2 == [madoka, oktavia, walpurgis],
    cartas(nivel = 6 y atributo \= agua, L3),
    L3 == [kyoko],
    cartas(no atributo = oscuridad y nivel >= 8, L4),
    L4 == [madoka, oktavia],
    cartas(atributo > luz, LSinSentido),
    LSinSentido == [].

%% Verifica todas las formas de consulta, mayúsculas, espacios extra y tildes.
test(leer_consulta_formas_y_normalizacion) :-
    leer_consulta("ternas con kyubey", Q1),
    Q1 == ternas(kyubey),
    leer_consulta("puentes de madoka a homura", Q2),
    Q2 == puentes(madoka, homura),
    leer_consulta("cadena de kyubey a walpurgis", Q3),
    Q3 == cadena(kyubey, walpurgis),
    leer_consulta("cuantas cartas con atributo luz", Q4),
    Q4 == cuantas(atributo = luz),
    leer_consulta("  CUÁNTAS   Cartas   CON   Nivel   Menor   Que   5  ", Q5),
    Q5 == cuantas(nivel < 5).

%% Verifica precedencia (no > y > o), asociatividad derecha y rechazo de entradas inválidas.
test(leer_consulta_precedencia_e_invalidas) :-
    leer_consulta("cartas con no nivel 1 y atributo luz o poder mayor que 2000", Q1),
    Q1 == cartas(((no nivel = 1) y atributo = luz) o poder > 2000),
    leer_consulta("cartas con nivel 1 o nivel 2 o nivel 3", Q2),
    Q2 == cartas(nivel = 1 o (nivel = 2 o nivel = 3)),
    \+ leer_consulta("", _),
    \+ leer_consulta("cartas con", _),
    \+ leer_consulta("puentes de madoka", _),
    \+ leer_consulta("dame todas las cartas", _).

:- end_tests(consultas_detalladas).
