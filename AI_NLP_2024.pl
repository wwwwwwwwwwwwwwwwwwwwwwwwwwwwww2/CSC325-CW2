% Program can regonise the type of the first word of the list.
% Parse tree is somehow unable to output correctly.


% Lexicon


% Pronouns
pro(i).
pro(you).
pro(she).
pro(he).
pro(we).
pro(they).
pro(us).
pro(them).
pro(it).

% Transitive and intransitive verbs
v(sleeps).
v(see).
v(sees).
v(hire).
v(hires).
v(breaks).
v(falls).
v(knows).


% Common nouns
n(man).
n(apple).
n(woman).
n(room).
n(chair).


% Determiners
det(the).
det(a).
det(two).
det(some).
det(three).
det(this).
det(that).
det(those).


% Prepositions
prep(in).
prep(on).
prep(by).
prep(under).
prep(with).
prep(to).
prep(from).

% Adjectives
adj(tall).
adj(short).
adj(red).
adj(young).
adj(old).

% Rules
s(Tree, Sentence, []) :-
    classify_word_list(Sentence, GroupList),
    build_tree(GroupList, Tree),
    output_tree(Tree).

classify_word_list([], []).
classify_word_list([Word | Rest], [Group | GroupList]) :-
    classify_word(Word, Group),
    classify_word_list(Rest, GroupList).


build_tree([], []) :- !.
build_tree([Group | GroupList], [Element | Subtree]) :-
    build_element(Group, Element),
    build_tree(GroupList, Subtree).

build_element(Group, Group(Word)) :-
    (Group = noun ; Group = pronoun ; Group = verb ; Group = adjective),
    !,
    nlp_lowercase(Group, LowerGroup),
    atom_concat(LowerGroup, '(', PreAtom),
    atom_concat(PreAtom, Word, Atom),
    atom_concat(Atom, ')', Element).
build_element(Group, Group) :-
    Group = determiner ; Group = preposition.

nlp_lowercase(noun, 'np').
nlp_lowercase(pronoun, 'pro').
nlp_lowercase(verb, 'vp').
nlp_lowercase(adjective, 'adj').

% Define rules to classify the first word into a group
classify_word(Word, Group) :-
    pro(Word), % Check if the word belongs to the pronoun group
    Group = pronoun.
classify_word(Word, Group) :-
    det(Word), % Words belonging to the determiner group
    Group = determiner.
classify_word(Word, Group) :-
    n(Word), % Words belonging to the noun group
    Group = noun.
classify_word(Word, Group) :-
    v(Word), % Words belonging to the verb group
    Group = verb.
classify_word(Word, Group) :-
    prep(Word), % Words belonging to the preposition group
    Group = preposition.
classify_word(Word, Group) :-
    adj(Word), % Words belonging to the adjective group
    Group = adjective.
classify_word(_, unknown). % Unknown words

% Output
output_tree(Tree) :-
    format("Parsed Tree: ~w~n", [Tree]).

% Parsing a sentence
parse_sentence(Sentence) :-
    s(Tree, Sentence, []).

v(bicen).

% Determiners
det(the).
det(a).
det(two).

% Prepositions
prep(in).
prep(on).
prep(by).
prep(under).
prep(with).
prep(to).
prep(from).

% Adjectives
adj(tall).
adj(short).
adj(red).
adj(young).
adj(old).
% Rules
s(Tree, Sentence, []) :-
    classify_word_list(Sentence, GroupList), % Classify the entire sentence into groups
    format("First word belongs to group: ~w~n", [GroupList]), % Report trace message
    build_tree(GroupList, Tree),
    output_tree(Tree).



% Helper predicate to match sentence with nouns and verbs
match_sentence([], [], []).
match_sentence([Word | Sentence], [Word | Nouns], Verbs) :-
    match_sentence(Sentence, Nouns, Verbs).
match_sentence([Word | Sentence], Nouns, [Word | Verbs]) :-
    match_sentence(Sentence, Nouns, Verbs).


vp(VP, Verbs, Rest) :-
    VP = vp(Aux, Verb, NP),
    match_auxiliary(Rest, Aux, Rest1),
    match_verb(Rest1, Verb, Rest2),
    np(NP, _, Rest2),
    match_sentence(Rest2, _, Verbs).

np(NP, Nouns, Rest) :-
    NP = np(Det, AP, N, PP),
    match_determiner(Rest, Det, Rest1),
    match_adjective(Rest1, AP, Rest2),
    match_noun(Rest2, N, Rest3),
    match_prepositional_phrase(Rest3, PP, Rest).

match_determiner([Word | Rest], Word, Rest) :-
    det(Word).
match_determiner(Words, '', Words).

match_adjective([Word | Rest], Word, Rest) :-
    adj(Word).
match_adjective(Words, '', Words).

match_noun([Word | Rest], Word, Rest) :-
    n(Word).
match_noun(Words, '', Words).

match_prepositional_phrase([Deg, Prep | Rest], [Deg, Prep, NP], Rest1) :-
    det(Deg), % Assuming degree adverbs can function as determiners in prepositional phrases
    prep(Prep),
    np(NP, _, Rest1).
match_prepositional_phrase([Prep | Rest], [Prep, NP], Rest1) :-
    prep(Prep),
    np(NP, _, Rest1).
match_prepositional_phrase(Words, '', Words).

match_auxiliary([is | Rest], is, Rest).
match_auxiliary([will | Rest], will, Rest).
match_auxiliary([has | Rest], has, Rest).
match_auxiliary(Words, '', Words).


match_verb([Word | Rest], Word, Rest) :-
    v(Word).
match_verb(Words, '', Words).

% Helper predicates
match_sentence([], [], []).
match_sentence([Word|Rest], [Word|Nouns], Verbs) :-
    n(Word),
    match_sentence(Rest, Nouns, Verbs).
match_sentence([Word|Rest], Nouns, [Word|Verbs]) :-
    v(Word),
    match_sentence(Rest, Nouns, Verbs).
match_sentence([_|Rest], Nouns, Verbs) :-
    match_sentence(Rest, Nouns, Verbs).

match_nouns([], []).
match_nouns([Word|Rest], Rest) :-
    n(Word),
    match_nouns(Rest, _).
match_nouns([_|Rest], Rest) :-
    match_nouns(Rest, _).

match_verbs([], []).
match_verbs([Word|Rest], Rest) :-
    v(Word),
    match_verbs(Rest, _).
match_verbs([_|Rest], Rest) :-
    match_verbs(Rest, _).