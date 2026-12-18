:- encoding(utf8).
/**
 * mundo_chiquito.pl
 *
 * Punto de entrada principal del proyecto Mundo Chiquito (CI-3661).
 * Declara los predicados dinámicos de la base de conocimiento, define los
 * operadores lógicos para las consultas y carga los submódulos del sistema.
 */

:- dynamic mostro/4, conjuro/1, en_mazo/2, en_mano/1.

% Operadores para condiciones de consultas (sección 3.5):
% 'no' liga más fuerte que 'y', y 'y' más fuerte que 'o'.
:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% Carga de los submódulos del proyecto.
:- ensure_loaded([nucleo, validacion_archivo, consultas]).
