categoryRank(full, 3).
categoryRank(associate, 2).
categoryRank(assistant, 1).

presidentNeedsToBeFromComission(T) :- thesis(T,P1,1), not prof(P1,_,_,_), mainEx(T,P,_), prof(P,_,_,0).

supRank(T,CR1) :- thesis(T,S,_),     prof(S,C,_,_), categoryRank(C,CR1).
mainRank(T,CR2):- mainEx(T,E,C), categoryRank(C,CR2).

hasMinEligibleRankForPresident(T,P) :-
    prof(P,C,_,_),
    categoryRank(C,CR),
    thesis(T,_,_),
    CR >=  #max { CR2 : supRank(T,CR2); CR3 : mainRank(T,CR3) }.

sameSectionAsSupervisor(T,P) :-
    thesis(T,S,_),
    prof(S,_,SecS,_),
    prof(P,_,SecP,_),
    SecP = SecS.

sameSectionAsMainEx(T,P) :-
    mainEx(T,E,_),
    prof(E,_,SecE,_),
    prof(P,_,SecP,_),
    SecP = SecE.

eligible(T,P) :-
	thesis(T,_,_),
    prof(P,C,Sec,_),
    not thesis(T,P,_),
    not coSup(T,P),
    not mainEx(T,P,_),
    not sameSectionAsSupervisor(T,P),
    not sameSectionAsMainEx(T,P),
    hasMinEligibleRankForPresident(T,P),
    not limit(P,0). % Excluding professors that cannot be president because of limit 0.

eligibleComission(T,P) :-
    eligible(T,P),
    prof(P,_,_,1).

eligibleToBePresident(T,P) :-
    presidentNeedsToBeFromComission(T),
    eligibleComission(T,P).

eligibleToBePresident(T,P) :-
    not presidentNeedsToBeFromComission(T),
    eligible(T,P).

1 { pres(T,P) : eligibleToBePresident(T,P) } 1 :- thesis(T,_,_).

:- limit(P,L), L > 0, #count { T : pres(T,P) } > L.

#show pres/2.