:- use_module(library(plunit)).
% Para correr: ?- run_tests.

:- begin_tests(predicates).

% ================================================================
% Parte 1 - Base de Dados
% ================================================================

test(numGenerosDistintos_1) :-
    numGenerosDistintos(N),
    assertion(N == 9).

test(numFaixasArtista_1) :-
    numFaixasArtista(imagineDragons, N),
    assertion(N == 36).

test(numFaixasArtista_2) :-
    numFaixasArtista(linkinPark, N),
    assertion(N == 101).

test(generosDoArtista_1) :-
    generosDoArtista(imagineDragons, Generos),
    assertion(Generos == [rock]).

test(faixaMaisPopularArtista_1) :-
    faixaMaisPopularArtista(imagineDragons, Nome, Popularidade),
    assertion(Nome == bones),
    assertion(Popularidade == 89).

test(faixaMaisEnergeticaArtista_1) :-
    faixaMaisEnergeticaArtista(evanescence, Nome, Energy),
    assertion(Nome == bringMeToLife),
    assertion(Energy =:= 0.94).

test(valenceMediaArtista_1) :-
    valenceMediaArtista(evanescence, Media),
    assertion(Media =:= 0.28).

test(valenceMediaArtista_2) :-
    valenceMediaArtista(redHotChiliPeppers, Media),
    assertion(Media =:= 0.50).

test(faixasDancaveisEnergeticasArtista_1) :-
    faixasDancaveisEnergeticasArtista(redHotChiliPeppers, Faixas, 0.7),
    assertion(Faixas == [theZephyrSong]).

test(artistasMaisPopulares_1) :-
    artistasMaisPopulares(50, 5, ListaTop),
    assertion(ListaTop ==
        [69.1-metallica,67.9-bTS,64.12-eNHYPEN,
         62.19-linkinPark,53.47-jubinNautiyal]).

% ================================================================
% Parte 2 - Suguru: consultas, verificacoes e insercao
% ================================================================

test(obtemCelula_1) :-
    puzzle(medium34, Puzzle),
    obtemCelula((3,2), Puzzle, Celula),
    assertion(Celula == (3,2,2)).

test(obtemCelula_2) :-
    puzzle(medium34, Puzzle),
    obtemCelula((1,1), Puzzle, (1,1,Num)),
    assertion(var(Num)).

test(obtemRegiao_1) :-
    puzzle(medium34, Puzzle),
    obtemRegiao((1,1), Puzzle, Regiao),
    eliminaVarsPuzzle([Regiao], [RegiaoLimpa]),
    assertion(RegiaoLimpa ==
        [(1,1,v),(1,2,v),(2,1,4),(3,1,v),(4,1,v)]).

test(naoPode_1, [fail]) :-
    puzzle(medium34, Puzzle),
    naoPode(2, (5,6), Puzzle).

test(naoPode_2) :-
    puzzle(medium34, Puzzle),
    naoPode(3, (5,6), Puzzle).

test(pode_1, [fail]) :-
    puzzle(medium34, Puzzle),
    pode(3, (5,6), Puzzle).

test(pode_2) :-
    puzzle(medium34, Puzzle),
    pode(2, (5,6), Puzzle).

test(insereNumero_1) :-
    puzzle(medium34, Puzzle),
    insereNumero(2, (5,6), Puzzle),
    obtemCelula((5,6), Puzzle, Celula),
    assertion(Celula == (5,6,2)).

test(insereNumero_2) :-
    puzzle(medium34, Puzzle),
    insereNumero(3, (5,6), Puzzle),
    obtemCelula((5,6), Puzzle, Celula),
    assertion(Celula == (5,6,3)).

test(insereNumero_3) :-
    puzzle(medium34, Puzzle),
    insereNumero(1, (6,6), Puzzle),
    obtemCelula((6,6), Puzzle, Celula),
    assertion(Celula == (6,6,1)).
    
test(insereNumero_4) :-
    puzzle(medium34, Puzzle),
    insereNumero(2, (6,6), Puzzle),
    obtemCelula((6,6), Puzzle, Celula),
    assertion(Celula == (6,6,1)).

% ================================================================
% Parte 2 - Suguru: heuristicas
% ================================================================

test(unicoCandidato_1) :-
    puzzle(medium34, Puzzle),
    unicoCandidato((5,6), Puzzle),
    obtemCelula((5,6), Puzzle, Celula),
    assertion(Celula == (5,6,2)).

test(regiaoQuaseCompleta_1) :-
    puzzle(medium34, Puzzle),
    insereNumero(2, (2,6), Puzzle),
    obtemRegiao((2,6), Puzzle, Regiao),
    regiaoQuaseCompleta(Regiao, Puzzle),
    assertion(Regiao ==
        [(2,6,2),(3,6,1),(4,5,3),(4,6,4)]).

test(unicoSitioPossivel_1) :-
    puzzle(medium34, Puzzle),
    obtemRegiao((6,5), Puzzle, Regiao),
    unicoSitioPossivel(Regiao, 3, Puzzle),
    obtemCelula((6,5), Puzzle, Celula),
    assertion(Celula == (6,5,3)).

% ================================================================
% Parte 2 e 3 - Resolucao
% ================================================================

test(resolve_1) :-
    puzzle(easy34, Puzzle),
    resolve(Puzzle),
    assertion(Puzzle ==
        [[(1,1,2),(1,2,3),(2,1,1),(2,2,5),(3,1,4)],
         [(1,3,4),(1,4,5),(2,3,2),(3,2,3),(3,3,1)],
         [(1,5,2),(2,4,3),(2,5,1),(3,4,4),(4,4,5)],
         [(3,5,2),(4,5,1)],
         [(4,1,1),(5,1,2),(5,2,3)],
         [(4,2,5),(4,3,2),(5,3,1),(5,4,3),(5,5,4)]]).

test(resolve_2) :-
    puzzle(medium34, Puzzle),
    resolve(Puzzle),
    eliminaVarsPuzzle(Puzzle, Puzzle1),
    assertion(Puzzle1 == 
    [[(1,1,v),(1,2,v),(2,1,4),(3,1,v),(4,1,3)],
     [(1,3,4),(2,2,3),(2,3,1),(3,2,2)],
     [(1,4,2),(1,5,v),(1,6,3),(2,5,v),(3,5,v)],
     [(2,4,3),(3,4,v),(4,4,v),(5,4,1),(5,5,5)],
     [(2,6,v),(3,6,v),(4,5,3),(4,6,4)],
     [(3,3,v),(4,2,v),(4,3,v),(5,2,v),(5,3,v)],
     [(5,1,v),(6,1,3),(6,2,v),(6,3,v),(6,4,v)],
     [(5,6,2),(6,5,3),(6,6,1)]]).

test(resolveTentativaErro_1) :-
    puzzle(medium34, Puzzle),
    resolveTentativaErro(Puzzle),
    assertion(Puzzle ==
        [[(1,1,1),(1,2,2),(2,1,4),(3,1,5),(4,1,3)],
         [(1,3,4),(2,2,3),(2,3,1),(3,2,2)],
         [(1,4,2),(1,5,1),(1,6,3),(2,5,4),(3,5,5)],
         [(2,4,3),(3,4,2),(4,4,4),(5,4,1),(5,5,5)],
         [(2,6,2),(3,6,1),(4,5,3),(4,6,4)],
         [(3,3,5),(4,2,1),(4,3,3),(5,2,4),(5,3,2)],
         [(5,1,2),(6,1,3),(6,2,1),(6,3,5),(6,4,4)],
         [(5,6,2),(6,5,3),(6,6,1)]]).

:- end_tests(predicates).
