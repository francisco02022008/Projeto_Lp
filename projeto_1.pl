:- encoding(utf8).
% 1122053 Francisco Filipe
:- style_check(-discontiguous).
:-set_prolog_flag(answer_write_options,[max_depth(0)]).
:- [codigoAuxiliar]. 
:- [spotify_kb].
:- [puzzles].

numGenerosDistintos(N):-
    findall(Genero, track(_, _, _, _, Genero, _), Generos),
    sort(Generos, GenerosDistintos),
    length(GenerosDistintos, N).

numFaixasArtista(Artista, N):-
    findall(IdFaixa,
     (track(IdFaixa, _, ListaArtistas, _, _, _), member(Artista, ListaArtistas)),  
     Ids),
    length(Ids, N), N > 0.

generosDoArtista(Artista, Generos):- 
    findall(Genero,
     (track(_, _, ListaArtistas, _, Genero, _), member(Artista, ListaArtistas)),
     Total),
    sort(Total, Generos), Generos \== [].

faixaMaisPopularArtista(Artista, Nome, Popularidade):-
    findall(P,
     (track(_, _, ListaArtistas, _, _, P), member(Artista, ListaArtistas)),
     ConjPop),
    max_list(ConjPop, Popularidade),
    track(_, Nome, ListaArtistas, _, _, Popularidade), member(Artista, ListaArtistas).

faixaMaisEnergeticaArtista(Artista, Nome, Energy):-
    findall(E,
     (track(Id, _, ListaArtistas, _, _, _), member(Artista, ListaArtistas),
     caracteristicas_audio(Id, _, E, _, _, _, _)),
     ConjEnergies),
    max_list(ConjEnergies, EnergiaBruta), arredonda(EnergiaBruta, Energy),  
    caracteristicas_audio(Id, _, EnergiaBruta, _, _, _, _),
    track(Id, Nome, ListaArtistas, _, _, _),
    member(Artista, ListaArtistas).

valenceMediaArtista(Artista, Media):-
    findall(V,
     (track(Id, _, ListaArtistas, _, _, _), member(Artista, ListaArtistas),
     caracteristicas_audio(Id, _, _, _, V, _, _)),
     ConjValence),
    %NumFaixas > 0, garante que falha se o Artista não existir
    length(ConjValence, NumFaixas), NumFaixas > 0, sum_list(ConjValence, SumValence),
    MediaBruta is SumValence / NumFaixas, arredonda(MediaBruta, Media).

faixasDancaveisEnergeticasArtista(Artista, Faixas, Valor):-
    %once, permite verificar primeiro se Artista existe e faz com que o predicado falhe caso o contrario
    once((track(_, _, ListaArtistas, _, _, _), member(Artista, ListaArtistas))),
    findall(Faixa,
        (track(Id, Faixa, Artistas, _, _, _), member(Artista, Artistas),
        caracteristicas_audio(Id, D, E, _, _, _, _), D > Valor, E > Valor), 
        ConjFaixas),
    sort(ConjFaixas, Faixas).

%1º auxiliar para o artistaMaisPopulares
mediapop(Artista, NumFaixas, Media):-
    findall(P,
     (track(_, _, ListaArtistas, _, _, P), member(Artista, ListaArtistas)),
     ConjPop),
    length(ConjPop, NumFaixas), sum_list(ConjPop, SumPop),
    MediaBruta is SumPop / NumFaixas, arredonda(MediaBruta, Media).

%2º auxiliar para o artistaMaisPopulares
primeirosN(N, Lista, Res) :-
    length(Res, N),
    append(Res, _, Lista).

artistasMaisPopulares(MinFaixas, N, ListaTop):-
    findall(Artista,
     (track(_, _, ListaArtistas, _, _, _), member(Artista, ListaArtistas)),  
     ConjArtistas), 
    sort(ConjArtistas, ArtistasOrg), 
    %filtrar quais artistas teem +faixas que o MinFaixas
    findall(Media-Artista,
     (member(Artista, ArtistasOrg), mediapop(Artista, NumFaixas, Media),
     NumFaixas >= MinFaixas),
     ArtistasAptos),
    %o sort desta forma, organiza por Decrescente
    sort(0, @>=, ArtistasAptos, ArtistasDecresc),
    primeirosN(N, ArtistasDecresc, ListaTop).

%---------------------------------------------------------------------------------------
%apartir daqui é codigo do jogo Seguru:
obtemCelula((L, C), Puzzle, Celula):-
   %vai comparar cada celula de cada região á (L, C) dada.
    member(Regiao, Puzzle),
    member(Celula, Regiao),
    Celula = (L, C, _).

obtemRegiao((L, C), Puzzle, Regiao):-
    member(Regiao, Puzzle),
    member((L, C, _), Regiao).

naoPode(_, (L, C), Puzzle) :-
    obtemCelula((L, C), Puzzle, (_, _, N)),
    nonvar(N).
naoPode(Num, (L, C), Puzzle):- 
    obtemRegiao((L, C), Puzzle, Regiao),
    %O member com as duas primeiras variaveis "vazias" faz com que percorra todas as celulas
    %da regiao, insere a variavel N na ultima variavel e compara com Num.
    member((_, _, N), Regiao), N == Num.
naoPode(Num, (L, C), Puzzle):-
    %uso do predicado "vizinhas" do codigoAuxiliar.pl
    vizinhas((L, C), Vizinhas),
    member(Celula, Vizinhas),
    obtemCelula(Celula, Puzzle, (_, _, N)),
    N == Num.

pode(Num, (L, C), Puzzle):- \+ naoPode(Num, (L, C), Puzzle).

insereNumero(Num, Coord, Puzzle):-
    obtemCelula(Coord, Puzzle, (_, _, N)),
    % "A -> B ; c" representa "se a condição A existir, entao B, senão C".
    (var(N) -> N = Num ; true).

unicoCandidato((L, C), Puzzle):-
    obtemRegiao((L, C), Puzzle, Regiao),
    length(Regiao, K),
    %[...] garante que a lista só tem um valor, 
    %isto só acontece se só um Num poder ser inserido em (L, C) 
    %(se houver mais que um Num q possa, o predicado falha).
    findall(Num, (between(1, K, Num), pode(Num, (L, C), Puzzle)), [Unico]),
    insereNumero(Unico, (L, C), Puzzle).

regiaoQuaseCompleta(Regiao, Puzzle) :-
    length(Regiao, K),
    %esta linha encontra o unico Num que não está associado a uma celula e mete-o em Falta.
    findall(Num, (between(1, K, Num), \+ (member((_, _, N), Regiao), N == Num)), [Falta]),
    %esta encontra a unica celula da regiao ainda sem numero associado e mete-a em Coord.
    findall((L, C), (member((L, C, N), Regiao), var(N)), [Coord]),
    insereNumero(Falta, Coord, Puzzle).

unicoSitioPossivel(Regiao, Num, Puzzle) :-
    findall((L, C), (member((L, C, _), Regiao), pode(Num, (L, C), Puzzle)), [Coord]),
    insereNumero(Num, Coord, Puzzle).

%1auxiliar para o predicado resolve(Puzzle).
aplicaUnicoCandidato([], _).
aplicaUnicoCandidato([(L, C, _) | Resto], Puzzle) :-
    ignore(unicoCandidato((L, C), Puzzle)),
    aplicaUnicoCandidato(Resto, Puzzle).

%2auxiliar para o predicado resolve(Puzzle).
aplicaQuaseCompleta([], _).
aplicaQuaseCompleta([Regiao| Resto], Puzzle) :-
    ignore(regiaoQuaseCompleta(Regiao, Puzzle)),
    aplicaQuaseCompleta(Resto, Puzzle).

%3auxiliars para o predicado resolve(Puzzle).
aplicaNumeros(0, _, _).
aplicaNumeros(Num, Regiao, Puzzle) :-
    Num > 0,
    ignore(unicoSitioPossivel(Regiao, Num, Puzzle)),
    Num1 is Num - 1,
    aplicaNumeros(Num1, Regiao, Puzzle).
aplicaUnicoSitio([], _).
aplicaUnicoSitio([Regiao | Resto], Puzzle) :-
    length(Regiao, K),
    aplicaNumeros(K, Regiao, Puzzle),
    aplicaUnicoSitio(Resto, Puzzle).

%finalmente o predicado resolve(Puzzle).
resolve(Puzzle) :-
    numeroPorPreencher(Puzzle, Antes),
    passagem(Puzzle),
    numeroPorPreencher(Puzzle, Depois),
    ( Antes == Depois -> true ; resolve(Puzzle) ).

passagem(Puzzle) :-
    append(Puzzle, Celulas),
    aplicaUnicoCandidato(Celulas, Puzzle),
    aplicaQuaseCompleta(Puzzle, Puzzle),
    aplicaUnicoSitio(Puzzle, Puzzle).


resolveTentativaErro(Puzzle) :-
    resolve(Puzzle),
    append(Puzzle, Celulas),
    preenche(Celulas, Puzzle).

%O between cria os Num possiveis, o pode filtra as inválidas e o insereNumero escreve o número. 
%Se mais à frente uma célula ficar sem opções, o retrocesso volta aqui e tenta o número seguinte.
preenche([], _).
preenche([(L, C, N) | Resto], Puzzle) :-
    ( nonvar(N) -> true ; obtemRegiao((L, C), Puzzle, Regiao), length(Regiao, K),
     between(1, K, Num), pode(Num, (L, C), Puzzle), insereNumero(Num, (L, C), Puzzle)),
    preenche(Resto, Puzzle).