categoryRank(full,3).
categoryRank(associate,2).
categoryRank(assistant,1).

%Normal Theses
eligible(T,P,CR) :-
    prof(P,C,_,_),
    categoryRank(C,CR),
    thesis(T,S,_), P != S,
    not coSup(T,P),
    not mainEx(T,P,_),
    not needsCommission(T).

% Needs Commission Member Rule 4
eligible(T,P,CR) :-
    prof(P,C,_,1),
    categoryRank(C,CR),
    thesis(T,S,_), P != S,
    not coSup(T,P),
    not mainEx(T,P,_),
    needsCommission(T).

1 { president(T,P,CR) : eligible(T,P,CR) } 1 :- thesis(T,_,_).

% 2 Condição

:- thesis(T,S,_), prof(S,_,SecS,_), president(T,P,_), prof(P,_,SecS,_).
:- mainEx(T,E,_), prof(E,_,SecE,_), president(T,P,_), prof(P,_,SecE,_).

% 3 Condição

:- president(_,P,_), limit(P,L), #count{T : president(T,P,_)} > L.

% 4 Condição

%* :- thesis(T,S,1),
   not prof(S,_,_,_),
   mainEx(T,E,_), prof(E,_,_,0),
   president(T,P,_), prof(P,_,_,0). *%

needsCommission(T) :-
    thesis(T,S,1),
    not prof(S,_,_,_).

:- needsCommission(T),
   mainEx(T,E,_), not prof(E,_,_,1),
   president(T,P,_), not prof(P,_,_,1).

% 5 Condição

:- president(T,P,CRP), thesis(T,S,_),
   prof(S,CS,_,_), categoryRank(CS,CRS), CRP < CRS.

:- president(T,P,CRP), mainEx(T,E,_),
   prof(E,CE,_,_), categoryRank(CE,CRE), CRP < CRE.

%#maximize { CR,T,P : president(T,P,CR) }.

%* betterPresident(T,CR) :-
    president(T,_,CR),
    eligible(T,_,CR2), CR2 > CR.

:- betterPresident(T,_). *%

% To show the president that might be eligible for a certain thesis.
%showEligible(T,P,CR) :- eligible(T,P,CR), T = t2.
%#show showEligible/3.


%#show president/3.
%#show eligible/3.
pres(T,P) :- president(T,P,_).
#show pres/2.
