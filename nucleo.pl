:- encoding(utf8).
/**
 * nucleo.pl
 *
 * Implementación del núcleo de Mundo Chiquito (sección 3.1) y la búsqueda
 * de cadenas mínimas mediante búsqueda en anchura (sección 3.2).
 */

:- dynamic mostro/4, conjuro/1, en_mazo/2, en_mano/1.

:- use_module(library(lists), [append/3, memberchk/2, reverse/2]).
:- use_module(library(apply), [maplist/3]).

%% compatibles(?A, ?B)
%
% Verdadero si A y B son mostros distintos del catálogo que comparten
% exactamente una característica entre nivel, atributo y poder.
compatibles(A, B) :-
    mostro(A, NivelA, AtribA, PoderA),
    mostro(B, NivelB, AtribB, PoderB),
    A \= B,
    coincide(NivelA, NivelB, C1),
    coincide(AtribA, AtribB, C2),
    coincide(PoderA, PoderB, C3),
    1 =:= C1 + C2 + C3.

% coincide(+X, +Y, -Valor)
% Auxiliar determinista que asigna 1 si X y Y son idénticos, o 0 en caso contrario.
coincide(X, Y, Valor) :-
    (   X == Y
    ->  Valor = 1
    ;   Valor = 0
    ).

%% terna(?M, ?P, ?B)
%
% Verdadero si (M, P, B) representa una jugada válida de Mundo Chiquito:
% M es un mostro en la mano, P es un mostro del mazo compatible con M, y
% B es un mostro del mazo compatible con P. Los conjuros nunca participan.
% B puede coincidir con M solo si M también está en el mazo.
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).

%% mundo_chiquito
%
% Imprime todas las ternas válidas en formato "M P B", una por línea,
% sin duplicados y en orden lexicográfico.
mundo_chiquito :-
    findall(Linea,
            (   terna(M, P, B),
                format(string(Linea), '~w ~w ~w', [M, P, B])
            ),
            Lineas0),
    sort(Lineas0, Lineas),
    imprimir_lineas(Lineas).

% imprimir_lineas(+Lineas)
% Imprime cada cadena de la lista en su propia línea.
imprimir_lineas([]).
imprimir_lineas([Linea | Resto]) :-
    writeln(Linea),
    imprimir_lineas(Resto).

%% puentes(+M, +B, -Ps)
%
% Unifica Ps con la lista ordenada y sin repetidos de los mostros del mazo
% que sirven de puente entre el mostro M y el mostro B (vacía si no hay).
puentes(M, B, Ps) :-
    findall(P,
            (   en_mazo(P, _),
                compatibles(M, P),
                compatibles(P, B)
            ),
            Ps0),
    sort(Ps0, Ps).

%% cadena_minima(?X, ?Y, -Cadena)
%
% Encuentra el camino más corto de mostros del catálogo desde X hasta Y
% usando búsqueda en anchura (BFS), donde cada par consecutivo es compatible.
% Para un mostro X, cadena_minima(X, X, [X]). Falla si no existe camino.
cadena_minima(X, Y, Cadena) :-
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    bfs([[X]], Y, [X], Cadena).

% bfs(+Frontera, +Objetivo, +Visitados, -Cadena)
% Cola de caminos invertidos para búsqueda en anchura. Mantiene los nodos
% ya visitados para garantizar la terminación incluso en grafos con ciclos.
bfs([[Objetivo | Resto] | _], Objetivo, _, Cadena) :-
    !, % Corte verde: la segunda cláusula exige Actual \= Objetivo, por lo que ambas son mutuamente excluyentes; evita dejar un punto de elección al hallar la meta.
    reverse([Objetivo | Resto], Cadena).
bfs([[Actual | Resto] | Cola], Objetivo, Visitados, Cadena) :-
    Actual \= Objetivo,
    findall(Sig,
            (   compatibles(Actual, Sig),
                \+ memberchk(Sig, Visitados)
            ),
            Sigs0),
    sort(Sigs0, Sigs),
    maplist(extender_camino([Actual | Resto]), Sigs, NuevosCaminos),
    append(Cola, NuevosCaminos, NuevaCola),
    append(Sigs, Visitados, NuevosVisitados),
    bfs(NuevaCola, Objetivo, NuevosVisitados, Cadena).

% extender_camino(+CaminoInv, +Nodo, -NuevoCaminoInv)
% Antepone Nodo al camino invertido actual.
extender_camino(CaminoInv, Nodo, [Nodo | CaminoInv]).
