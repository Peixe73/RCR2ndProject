%* Existing Facts *%

%* Prof(idProf, category, section, isInScientificCommission) *%
%* Limit(idProf, maxThesis) *%
%* Thesis(idThesis, idProf, isRealizedInCompany) *%
%* coSup(idThesis, idProf) *%
%* mainEx(idThesis, idProf, category) *%

%* Need to Define new Facts *%

%* The president, however, has to be assigned from the pool
 of the professors, each belonging to a section of the department and with a category (full, associate, or
 assistant professor- from highest to lowest category). *%
%* President(idProf, section, category) ?*%
%* The thing is that president already has section and category on idProf, and not only that we need to rank them by categories *%

%* Ranking Categories - category (full, associate, or assistant professor- from highest to lowest category). *%

categoryRank(full, 3).
categoryRank(associate, 2).
categoryRank(assistant, 1).

%1 { president(T,P,CR) : prof(P,C,_,_), categoryRank(C, CR) } 1 :- thesis(T,_,_).

%* 1 -> Clearly, neither the supervisor (or any of the co-supervisors) nor the main examiner of a thesis can be president of the same thesis. *%
%This means that for each thesis, theres only one president, so Thesis should be the first parameter and not professor.

%* Showing the category of the president, instead of the raw number of the rank of the respective category (Still needs Tweaking, not showing all models) *%
% presidentReadable(T,P,C) :- president(T,P,CR), categoryRank(C,CR).

%:- president(T,P,CR), thesis(T,S,_), P = S.
%:- president(T,P,CR), coSup(T,C), P = C.
%:- president(T,P,CR), mainEx(T,E,_), P = E.

presidentNeedsToBeFromComission(T) :- thesis(T,P1,1), not prof(P1,_,_,_), mainEx(T,P,_), prof(P,_,_,0).


supRank(T,CR1) :- thesis(T,S,_), prof(S,C,_,_), categoryRank(C,CR1).
mainRank(T,CR2):- mainEx(T,E,C), categoryRank(C,CR2).

hasMinEligibleRankForPresident(T,P) :-
    prof(P,C,_,_),
    categoryRank(C,CR),
    thesis(T,_,_),
    CR >=  #max { CR2 : supRank(T,CR2); CR3 : mainRank(T,CR3) }.


%P -> Pres, S -> Sup
%*
hasMinEligibleRankForPresident(T,P) :-
    thesis(T,S,_),

    prof(P,C,_,_),
    prof(S,C1,_,_),

    mainEx(T,E,C2),
    categoryRank(C,CR),
    categoryRank(C1,CR1),
    categoryRank(C2,CR2),
    CR >= CR1,
    CR >= CR2.
*%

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

eligible(T,P,CR) :-
	thesis(T,_,_),
    prof(P,C,Sec,_),
    categoryRank(C,CR),
    not thesis(T,P,_),
    not coSup(T,P),
    not mainEx(T,P,_),
    not sameSectionAsSupervisor(T,P),
    not sameSectionAsMainEx(T,P),
    hasMinEligibleRankForPresident(T,P),
    not limit(P,0). % Excluding professors that cannot be president because of limit 0.
    %need to do hasReach the limit, caso o professor tenha um numero limitado e pequeno

%#show eligible/3.

eligibleComission(T,P,CR) :-
    eligible(T,P,CR),
    prof(P,_,_,1).

eligibleToBePresident(T,P,CR) :-
    presidentNeedsToBeFromComission(T),
    eligibleComission(T,P,CR).

eligibleToBePresident(T,P,CR) :-
    not presidentNeedsToBeFromComission(T),
    eligible(T,P,CR).


1 { president(T,P,CR) : eligibleToBePresident(T,P,CR) } 1 :- thesis(T,_,_).
%* 2 -> If the supervisor or the main examiner are from the department, then the president must not be from the same section of the department *%

% --- alias for readability: president chosen earlier has form president(T,P,CR) ---
pres(T,P) :- president(T,P,_).

% consider only department professors
isProf(P) :- prof(P,_,_,_).

% counts for each role (only for professors in the department)
count_pres(P,NP) :- isProf(P), NP = #count { T : pres(T,P) }.
count_main(P,NM) :- isProf(P), NM = #count { T : mainEx(T,P,_) }.
count_sup(P,NS)  :- isProf(P), NS = #count { T : thesis(T,P,_) }.


% effort: president -> 1, supervisor -> 1, main examiner -> 2
% --- effort 
effort(P,E) :- count_pres(P,NP), count_main(P,NM), count_sup(P,NS), E = NP + 2*NM + NS.


% total number of professors
nProf(N) :- N = #count { P : isProf(P) }.
nThesis(N) :- N = #count{T : thesis(T,_,_)}.

%total number of thesis


% total effort
%totalEff(T) :- T = #sum { E,P : effort(P,E) }.
totalEff(T) :- nThesis(N), T = N*4.

scale(1).   % to avoid fractions

maxAvgBound(Max) :-
    totalEff(T),
    Max = T.

avgCandidate(A) :-
    maxAvgBound(Max),
    A = 0..Max.   % safe upper bound

avgLower(L) :- totalEff(T), nProf(N), scale(S), L=0..500, L = (T*S)/N - S.
avgUpper(U) :- totalEff(T), nProf(N), scale(S), U=0..2000, U = (T*S)/N + S.

avgCandidate(A) :-
    avgLower(L), avgUpper(U),
    A = L..U.

avgEffScaled(A) :-
    avgCandidate(A),
    totalEff(T), nProf(N),
    A  = T/N.

% deviation for each professor: (E - A)^2
dev_sq(P,DS) :-
    effort(P,E), avgEffScaled(A),
    DS = (E - A) * (E - A).

% minimize total deviation
#minimize { DS : dev_sq(P,DS) }.

#show pres/2.
%#show totalEff/1.
%#show effort/2.