:- encoding(utf8).
:- dynamic mostro/4, conjuro/1, en_mazo/2, en_mano/1.

%% ============================================================================
%% Validación y archivo de mazos (Secciones 3.3 y 3.4)
%% ============================================================================

%% ----------------------------------------------------------------------------
%% Carga y guardado de mazos (Sección 3.4)
%% ----------------------------------------------------------------------------

%! cargar_mazo(+Archivo) is det.
%
%  Limpia el catálogo, el mazo y la mano actuales de la base de conocimiento
%  y carga todos los hechos contenidos en Archivo (con codificación UTF-8).
%  También carga mazos con errores semánticos; estos los detecta errores_mazo/1.
cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    setup_call_cleanup(
        open(Archivo, read, Flujo, [encoding(utf8)]),
        leer_y_afirmar_hechos(Flujo),
        close(Flujo)
    ).

%! leer_y_afirmar_hechos(+Flujo) is det.
%
%  Lee términos de Flujo hasta alcanzar end_of_file y los afirma con assertz/1.
leer_y_afirmar_hechos(Flujo) :-
    read(Flujo, Termino),
    (   Termino == end_of_file
    ->  true
    ;   assertz(Termino),
        leer_y_afirmar_hechos(Flujo)
    ).

%! guardar_mazo(+Archivo) is det.
%
%  Escribe en Archivo el catálogo (mostro/4 y conjuro/1), el mazo (en_mazo/2)
%  y la mano (en_mano/1) actuales, un hecho por línea terminado en punto,
%  citando átomos cuando hace falta para que cargar_mazo/1 los recupere igual.
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Flujo, [encoding(utf8)]),
        escribir_base_conocimiento(Flujo),
        close(Flujo)
    ).

%! escribir_base_conocimiento(+Flujo) is det.
%
%  Escribe todos los hechos dinámicos del mazo actual en Flujo.
escribir_base_conocimiento(Flujo) :-
    forall(
        mostro(Nombre, Nivel, Atributo, Poder),
        format(Flujo, '~q.~n', [mostro(Nombre, Nivel, Atributo, Poder)])
    ),
    forall(
        conjuro(Nombre),
        format(Flujo, '~q.~n', [conjuro(Nombre)])
    ),
    forall(
        en_mazo(Nombre, Copias),
        format(Flujo, '~q.~n', [en_mazo(Nombre, Copias)])
    ),
    forall(
        en_mano(Nombre),
        format(Flujo, '~q.~n', [en_mano(Nombre)])
    ).

%% ----------------------------------------------------------------------------
%% Validación del mazo (Sección 3.3)
%% ----------------------------------------------------------------------------

%! mazo_valido is semidet.
%
%  Tiene éxito si y solo si el catálogo, el mazo y la mano actuales no tienen
%  ningún error de validación.
mazo_valido :-
    errores_mazo([]).

%! errores_mazo(-Es) is det.
%
%  Unifica Es con la lista ordenada y sin duplicados (mediante sort/2) de
%  todos los errores encontrados en el catálogo, el mazo y la mano actuales.
errores_mazo(Es) :-
    findall(Error, error_mazo(Error), ErroresBrutos),
    sort(ErroresBrutos, Es).

%! error_mazo(-Error) is nondet.
%
%  Genera cada error de validación presente en la base de conocimiento actual.

% Copias en mazo fuera del rango entero 1..3.
error_mazo(copias_invalidas(Nombre, Copias)) :-
    en_mazo(Nombre, Copias),
    \+ (integer(Copias), between(1, 3, Copias)).

% Carta repetida en múltiples hechos en_mazo/2.
error_mazo(repetida_en_mazo(Nombre)) :-
    en_mazo(Nombre, _),
    findall(1, en_mazo(Nombre, _), [_, _ | _]).

% Carta nombrada en el mazo o en la mano que no existe en el catálogo.
% Nombre se instancia antes de la negación para que esta sea segura.
error_mazo(desconocida(Nombre)) :-
    (en_mazo(Nombre, _) ; en_mano(Nombre)),
    \+ en_catalogo(Nombre).

% Carta conjuro presente en la mano (la mano solo debe tener mostros válidos).
error_mazo(mano_no_mostro(Nombre)) :-
    en_mano(Nombre),
    conjuro(Nombre).

% Nombre definido más de una vez en el catálogo (mostro/mostro, conjuro/conjuro
% o mostro/conjuro).
error_mazo(duplicada(Nombre)) :-
    en_catalogo(Nombre),
    findall(1, en_catalogo(Nombre), [_, _ | _]).

% Nivel de mostro que no es un entero entre 1 y 12.
error_mazo(nivel_invalido(Nombre, Nivel)) :-
    mostro(Nombre, Nivel, _, _),
    \+ (integer(Nivel), between(1, 12, Nivel)).

% Poder de mostro negativo, no entero o que no es múltiplo de 50.
error_mazo(poder_invalido(Nombre, Poder)) :-
    mostro(Nombre, _, _, Poder),
    \+ (integer(Poder), Poder >= 0, 0 =:= Poder mod 50).

% Atributo de mostro que no pertenece a los siete atributos válidos.
error_mazo(atributo_invalido(Nombre, Atributo)) :-
    mostro(Nombre, _, Atributo, _),
    \+ (atom(Atributo), atributo_valido(Atributo)).

%! en_catalogo(?Nombre) is nondet.
%
%  Tiene éxito si Nombre aparece como mostro/4 o conjuro/1 en el catálogo.
en_catalogo(Nombre) :-
    mostro(Nombre, _, _, _).
en_catalogo(Nombre) :-
    conjuro(Nombre).

%! atributo_valido(?Atributo) is nondet.
%
%  Enumera los siete atributos permitidos para una carta mostro.
atributo_valido(agua).
atributo_valido(fuego).
atributo_valido(viento).
atributo_valido(tierra).
atributo_valido(luz).
atributo_valido(oscuridad).
atributo_valido(divino).
