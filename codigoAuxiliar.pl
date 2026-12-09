% Ficheiro dado. Nao alterar.


/* 
arredonda(X, Y): verdade se Y corresponde a arredondar X para duas casas decimais

Exemplo:
?- arredonda(3.6688, X).
X = 3.67.
*/
arredonda(X, Y) :-
    Y is round(X * 100) / 100.
        
/*
vizinhas((L, C), Vizinhas):  verdade se Vizinhas e a lista das 8
coordenadas vizinhas das coordenadas (L, C): cima, baixo, esquerda, direita
e as 4 diagonais. Nao verifica se essas coordenadas existem de facto
no tabuleiro.

Exemplo:
?- vizinhas((2,2), Viz).
Viz = [(1,1),(1,2),(1,3),(2,1),(2,3),(3,1),(3,2),(3,3)].
*/
vizinhas((L, C), Vizinhas) :-
   L1 is L - 1, L2 is L + 1,
   C1 is C - 1, C2 is C + 1,
   Vizinhas = [(L1, C1), (L1, C), (L1, C2),
               (L, C1), (L, C2),
               (L2, C1), (L2, C), (L2, C2)].

/*
numeroPorPreencher(Puzzle, N): verdade se N for o numero de casas
de Puzzle que ainda estao por preencher (variaveis).
*/

numeroPorPreencher(Puzzle, N) :-
   append(Puzzle, Todas),
   findall(1, (member((_, _, V), Todas), var(V)), Lista),
   length(Lista, N).

/*
Para se visualizar de modo mais amigo as matrizes do suguru
*/
 
:- use_module(library(ansi_term)).

visualiza(Puzzle) :-
    dimensao(Puzzle, N),
    forall(between(1, N, L),
           (linha(L, N, Puzzle),
            nl)).

dimensao(Puzzle, N) :-
    findall(X,
            (member(R, Puzzle),
             member((L,C,_), R),
             (X = L ; X = C)),
            Xs),
    max_list(Xs, N).

celula(L, C, Puzzle, V, R) :-
    nth1(R, Puzzle, Regiao),
    member((L,C,V), Regiao),
    !.

linha(L, N, Puzzle) :-
    forall(between(1, N, C),
           imprime_celula(L, C, Puzzle)).

imprime_celula(L, C, Puzzle) :-
    ( celula(L, C, Puzzle, V, R) ->
        valor(V, X),
        cor(R, Cor),
        ansi_format([fg(Cor)], '| ~w ', [X])
    ;   write('|   ')
    ).

valor(V, '_') :-
    var(V),
    !.

valor(V, V).

cor(1, red).
cor(2, blue).
cor(3, green).
cor(4, yellow).
cor(5, magenta).
cor(6, cyan).
cor(7, red).
cor(8, blue).
cor(9, green).
cor(10, yellow).
cor(11, magenta).
cor(12, cyan).
cor(13, red).
cor(14, blue).
cor(15, green).
cor(16, yellow).

/*
 Para ajudar as comparações de soluções dado que o operado == vai dar asneira a comparar
 variáveis
*/

eliminaVarsPuzzle([], []) :- !.
eliminaVarsPuzzle([Regiao | Tail], [RegiaoLimpa | TailLimpa]) :- 
     limpaRegiao(Regiao, RegiaoLimpa),
     eliminaVarsPuzzle(Tail, TailLimpa).
    
limpaRegiao([], []) :- !.
     
limpaRegiao([(L, C, Elem) | Tail], [(L, C, v) | TailLimpa]) :-
    var(Elem), !,
    limpaRegiao(Tail, TailLimpa). 

limpaRegiao([(L, C, Elem) | Tail], [(L, C, Elem) | TailLimpa]) :-
    limpaRegiao(Tail, TailLimpa). 
    