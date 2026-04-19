% ============================================
% FAMILY TREE PROGRAM
% ============================================


% ============================================
% 1. BASIC FACTS
% ============================================

parent(john, mary).
parent(john, james).
parent(john, sarah).
parent(mary, lisa).
parent(mary, tom).
parent(james, emma).
parent(james, oliver).
parent(sarah, lucas).
parent(sarah, mia).
parent(robert, john).
parent(robert, alice).
parent(elizabeth, john).
parent(elizabeth, alice).
parent(alice, peter).
parent(alice, susan).

male(john). male(james). male(robert).
male(tom).  male(oliver). male(lucas). male(peter).

female(mary). female(sarah). female(elizabeth).
female(alice). female(lisa). female(emma).
female(mia).  female(susan).

% ============================================
% 2. DERIVED RULES
% ============================================

child(X, Y)          :- parent(Y, X).
grandparent(X, Y)    :- parent(X, Z), parent(Z, Y).
great_grandparent(X, Y) :- parent(X, Z), grandparent(Z, Y).

sibling(X, Y) :- parent(P, X), parent(P, Y), X \= Y.
brother(X, Y) :- sibling(X, Y), male(X).
sister(X, Y)  :- sibling(X, Y), female(X).

ancestor(X, Y)   :- parent(X, Y).
ancestor(X, Y)   :- parent(X, Z), ancestor(Z, Y).
descendant(X, Y) :- ancestor(Y, X).

cousin(X, Y) :-
    parent(PX, X), parent(PY, Y),
    sibling(PX, PY), X \= Y.

second_cousin(X, Y) :-
    grandparent(GPX, X), grandparent(GPY, Y),
    sibling(GPX, GPY), X \= Y.

aunt(X, Y)   :- parent(P, Y), sibling(P, X), female(X).
uncle(X, Y)  :- parent(P, Y), sibling(P, X), male(X).
niece(X, Y)  :- sibling(Y, P), parent(P, X), female(X).
nephew(X, Y) :- sibling(Y, P), parent(P, X), male(X).

related(X, Y) :- ancestor(X, Y).
related(X, Y) :- ancestor(Y, X).
related(X, Y) :- common_ancestor(X, Y, _), X \= Y. 

common_ancestor(X, Y, A) :- ancestor(A, X), ancestor(A, Y).

% ============================================
% 3. LIST-RETURNING UTILITIES (no duplicates)
% ============================================

children_of(Parent, Kids) :-
    findall(C, parent(Parent, C), Raw), sort(Raw, Kids).

grandchildren_of(GP, GC) :-
    findall(C, grandparent(GP, C), Raw), sort(Raw, GC).

siblings_of(X, Sibs) :-
    findall(S, sibling(X, S), Raw), sort(Raw, Sibs).

cousins_of(X, Cousins) :-
    findall(C, cousin(X, C), Raw), sort(Raw, Cousins).

ancestors_of(X, Ancestors) :-
    findall(A, ancestor(A, X), Raw), sort(Raw, Ancestors).

descendants_of(X, Desc) :-
    findall(D, descendant(D, X), Raw), sort(Raw, Desc).

common_ancestors_of(X, Y, Ancestors) :-
    findall(A, common_ancestor(X, Y, A), Raw), sort(Raw, Ancestors).

print_family(Person) :-
    format('~n--- ~w ---~n', [Person]),
    children_of(Person, Kids),
    format('Children: ~w~n', [Kids]),
    grandchildren_of(Person, Grands),
    format('Grandchildren: ~w~n', [Grands]).



% ============================================
% 4. RUN ALL QUERIES
% ============================================

% Clean version - specify exactly what to print for each query type
run(Goal, Label, PrintVar) :-
    format('~w~n  => ', [Label]),
    (call(Goal) ->
        format('~w~n', [PrintVar])
    ;
        format('false~n')
    ).

% Or better yet - a custom printer for each query
run_all :-
    nl,
    writeln('===== DIRECT RELATIONSHIPS ====='),
    children_of(john, Kids), format('children_of(john) => ~w~n', [Kids]),
    children_of(mary, Kids2), format('children_of(mary) => ~w~n', [Kids2]),
    parent(P, lisa), format('parent(?, lisa) => ~w~n', [P]),

    writeln('===== SIBLINGS ====='),
    siblings_of(mary, Sibs), format('siblings_of(mary) => ~w~n', [Sibs]),
    (sibling(james, sarah) -> format('sibling(james, sarah) => true~n') ; format('sibling(james, sarah) => false~n')),
    brother(B, mary), format('brother(?, mary) => ~w~n', [B]),
    sister(S, james), format('sister(?, james) => ~w~n', [S]),

    writeln('===== GRANDPARENT ====='),
    grandchildren_of(robert, GC1), format('grandchildren_of(robert) => ~w~n', [GC1]),
    grandchildren_of(john, GC2), format('grandchildren_of(john) => ~w~n', [GC2]),
    (grandparent(john, emma) -> format('grandparent(john, emma) => true~n') ; format('grandparent(john, emma) => false~n')),
    (grandparent(elizabeth, emma) -> format('grandparent(elizabeth, emma) => true~n') ; format('grandparent(elizabeth, emma) => false~n')),

    writeln('===== GREAT-GRANDPARENT ====='),
    (great_grandparent(robert, lisa) -> format('great_grandparent(robert, lisa) => true~n') ; format('great_grandparent(robert, lisa) => false~n')),
    findall(GGP, great_grandparent(GGP, lisa), GGPList), format('great_grandparent(?, lisa) => ~w~n', [GGPList]),

    writeln('===== ANCESTORS / DESCENDANTS ====='),
    ancestors_of(mia, Anc), format('ancestors_of(mia) => ~w~n', [Anc]),
    ancestors_of(lisa, Anc2), format('ancestors_of(lisa) => ~w~n', [Anc2]),
    descendants_of(john, Desc), format('descendants_of(john) => ~w~n', [Desc]),
    descendants_of(robert, Desc2), format('descendants_of(robert) => ~w~n', [Desc2]),
    (ancestor(robert, oliver) -> format('ancestor(robert, oliver) => true~n') ; format('ancestor(robert, oliver) => false~n')),
    (ancestor(elizabeth, emma) -> format('ancestor(elizabeth, emma) => true~n') ; format('ancestor(elizabeth, emma) => false~n')),

    writeln('===== COUSINS ====='),
    cousins_of(emma, Cous1), format('cousins_of(emma) => ~w~n', [Cous1]),
    cousins_of(lisa, Cous2), format('cousins_of(lisa) => ~w~n', [Cous2]),
    (cousin(lisa, tom) -> format('cousin(lisa, tom) => true~n') ; format('cousin(lisa, tom) => false~n')),
    (cousin(emma, lucas) -> format('cousin(emma, lucas) => true~n') ; format('cousin(emma, lucas) => false~n')),

    writeln('===== AUNT / UNCLE / NIECE / NEPHEW ====='),
    findall(A, aunt(A, lucas), AuntList), format('aunt(?, lucas) => ~w~n', [AuntList]),
    findall(U, uncle(U, lisa), UncleList), format('uncle(?, lisa) => ~w~n', [UncleList]),
    (niece(susan, john) -> format('niece(susan, john) => true~n') ; format('niece(susan, john) => false~n')),
    (nephew(tom, james) -> format('nephew(tom, james) => true~n') ; format('nephew(tom, james) => false~n')),

    writeln('===== COMMON ANCESTORS ====='),
    common_ancestors_of(emma, lucas, Com1), format('common_ancestors_of(emma, lucas) => ~w~n', [Com1]),
    common_ancestors_of(lisa, emma, Com2), format('common_ancestors_of(lisa, emma) => ~w~n', [Com2]),

    writeln('===== RELATED ====='),
    (related(mary, peter) -> format('related(mary, peter) => true~n') ; format('related(mary, peter) => false~n')),
    (related(robert, lisa) -> format('related(robert, lisa) => true~n') ; format('related(robert, lisa) => false~n')),

    writeln('===== SECOND COUSIN ====='),
    (second_cousin(_, _) -> format('second_cousin(X, Y) => true~n') ; format('second_cousin(X, Y) => false~n')),

    writeln('===== DONE ====='), nl.