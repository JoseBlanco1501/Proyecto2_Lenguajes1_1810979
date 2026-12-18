% Mazo propio: Cuerpos Celestes (CI-3661, Proyecto 2).
% Contiene 10 mostros y 2 conjuros en el catálogo, y produce 11 ternas válidas.

% Catálogo de mostros
mostro(solaris, 8,  luz,       2800).
mostro(selene,  8,  agua,      2400).
mostro(aether,  4,  luz,       1600).
mostro(ignis,   6,  fuego,     2400).
mostro(ventus,  4,  viento,    1800).
mostro(terra,   5,  tierra,    1800).
mostro(umbra,   6,  oscuridad, 2200).
mostro(neptuno, 3,  agua,      1200).
mostro(fenix,   7,  fuego,     2600).
mostro(celeste, 10, divino,    3500).

% Catálogo de conjuros
conjuro(mundo_chiquito).
conjuro(eclipse_lunar).

% Mazo (terra no está en el mazo para ilustrar el límite de copias en mano)
en_mazo(solaris,        2).
en_mazo(selene,         3).
en_mazo(aether,         2).
en_mazo(ignis,          2).
en_mazo(ventus,         3).
en_mazo(umbra,          2).
en_mazo(neptuno,        3).
en_mazo(fenix,          1).
en_mazo(celeste,        1).
en_mazo(mundo_chiquito, 3).
en_mazo(eclipse_lunar,  2).

% Mano
en_mano(solaris).
en_mano(ignis).
en_mano(terra).
