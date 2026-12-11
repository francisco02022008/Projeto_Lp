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
    %para criar uma lista com todos os artistas possiveis
    findall(Artista,
     (track(_, _, ListaArtistas, _, _, _), member(Artista, ListaArtistas)),  
     ConjArtistas), 
    sort(ConjArtistas, ArtistasOrg), 
    %filtrar quantos destes teem +faixas que o MinFaixas
    findall(Media-Artista,
     (member(Artista, ArtistasOrg), mediapop(Artista, NumFaixas, Media),
     NumFaixas >= MinFaixas),
     ArtistasAptos),
    %o sort desta forma, organiza por Decrescente
    sort(0, @>=, ArtistasAptos, ArtistasDecresc),
    primeirosN(N, ArtistasDecresc, ListaTop).

%apartir daqui é codigo do jogo Seguru:
obtemCelula((L, C), Puzzle, Celula):-
   %vai comparar cada celula de cada região á (L, C) dada
    member(Regiao, Puzzle),
    member(Celula, Regiao),
    Celula = (L, C, _).

obtemRegiao((L, C), Puzzle, Regiao):-
    member(Região, Puzzle),
    member((L, C), Regiao).
    