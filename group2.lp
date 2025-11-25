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

%#show eligible/3.


% 1 { president(T,P,CR) : prof(P,C,_,_), categoryRank(C,CR), not thesis(T,P,_), not coSup(T,P), not mainEx(T,P,_), not limit(P,0) } 1 :- thesis(T,_,_).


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

%* First Try (No Answers) *%
%* consideration2 :- thesis(T,S,_), mainEx(T,E,_), prof(S,_,SecS,_), prof(E,_,SecE,_), SecS = SecE, president(P,T,CR), prof(P,_,SecP,_), SecP != SecS.
:- not consideration2. *%

%* Second Try (Dividing the Expression because of "OR")*%
%:- president(T,P,_), thesis(T,S,_), prof(S,_,SecS,_), prof(P,_,SecP,_), SecP = SecS.
%:- president(T,P,_), thesis(T,_,_), mainEx(T,E,_), prof(E,_,SecE,_), prof(P,_,SecP,_), SecP = SecE.	

%* Third Try *%
internalSection(T, Sec) :- thesis(T,S,_),    prof(S,_,Sec,_).
internalSection(T, Sec) :- mainEx(T,E,_),    prof(E,_,Sec,_).
internalSection(T, none) :- thesis(T,S,_), not prof(S,_,_,_).  % external
internalSection(T, none) :- mainEx(T,E,_), not prof(E,_,_,_).  % external
%:- president(T,P,_), internalSection(T,Sec), prof(P,_,Sec,_).
%* Find eligible presidents outside supervisor/mainEx section *%
eligibleOutsideSection(T,P,CR) :-
    eligibleToBePresident(T,P,CR),
    prof(P,_,SecP,_),
    internalSection(T, SecS),
    SecP != SecS.

% Only forbid same-section presidents if there is actually an alternative
:- president(T,P,_),
   prof(P,_,SecP,_),
   internalSection(T,SecS),
   SecP = SecS,
   #count { P2 : eligibleOutsideSection(T,P2,CR2) } > 0.

%* 3 -> Some professors have a limit of the number of theses they can be assigned to as president. *%
%* Need to probably test edge cases like limit(P, 0) *%
%:- president(T,P,_), limit(P,0).
:- president(T,P,CR), limit(P,L), L > 0, #count { T1 : president(T1,P,CR1) } > L.

%* 4 -> There is a special category of theses, realized in a company, with a supervisor from outside of the
 department, where at least one of the jury members must be from the scientific commission of the
 course (either the appointed main examiner or the president). *%

%* First Try (No answer because i think i am saying that both need to be from scientific commision, or because of the not prof section) *%
%* :- thesis(T,S,1), not prof(S,_,_,_), president(T,P,_), prof(P,_,_,0).
:- thesis(T,S,1), not prof(S,_,_,_), mainEx(T,E,_), prof(E,_,_,0). *%

%* Second Try (Prohibiting both the president and the main examiner not being in the comission, so it only leaves the cases where at least one of them is present)*%
:- thesis(T,S,1), not prof(S,_,_,_), president(T,P,_), mainEx(T,E,_), prof(P,_,_,0), prof(E,_,_,0).

%* 5 ->  The category of the president must not be below the category of either the main examiner or the supervisor *%
%* First Try (Conflict with the Highest Category Rulling) *%
%:- president(T,P,CRP), thesis(T, S,_), prof(S,CS,_,_), categoryRank(CS, CRS), CRP < CRS.
%:- president(T,P,CRP), thesis(T,_,_), mainEx(T,E,_), prof(E,CE,_,_), categoryRank(CE, CRE), CRP < CRE.
%* 2nd Try *%
% ????

% Now, we also need to pick the president with the highest category possible for each thesis.
% 1st Try -> We do this by maximizing the global category rank of all the selected presidents. Probably not desired.
% #maximize { CR,T,P : president(T,P,CR) }.

%* 2nd Try -> Highest Rank per thesis*%
%* This means that we first need to define the professors eligible for each thesis. Maybe not efficient, because we do the max for every possible case *%
%maxRank(T,MaxR) :- MaxR = #max { CR : prof(P,C,_,_), categoryRank(C,CR), not thesis(T,P,_), not coSup(T,P), not mainEx(T,P,_) }, thesis(T,_,_).
%:- president(T,P,CR), maxRank(T,MaxR), CR < MaxR.

%* 3rd Try -> Highest Rank per Thesis (same concept, but trying to refute all possible cases where there exist another case better than the ones we have) *%
%higherRankAvailable(T) :- president(T,P,CR), prof(P2,C2,_,_), categoryRank(C2,CR2), CR2 > CR, not thesis(T,P2,_), not coSup(T,P2), not mainEx(T,P2,_).

%:- higherRankAvailable(T).

%* 4th Try *%
%* This seems to work as intended, however it shows other models besides the ones that are maximum ones. Also, on the bigger dataset it isn't instant, which maybe isn't good. *%
% #maximize { CR,T : president(T,P,CR) }.

%* 5th Try *%
% Compute max category among remaining eligible presidents

%* pq é q temos de fazer isto sequer?
maxEligible(T, MaxCR) :-
    MaxCR = #max { CR : eligibleToBePresident(T,P,CR) },
    #count { P : eligibleToBePresident(T,P,CR) } > 0,
    thesis(T,_,_).
% The count is for ensuring there is at least one candidate.

maxEligibleCandidate(T,P,CR) :-
    eligibleToBePresident(T,P,CR),
    maxEligible(T,MaxCR),
    CR = MaxCR.
% Enforce that only max category presidents are chosen

:- president(T,P,CR),
   maxEligible(T,MaxCR),
   CR < MaxCR,
   #count { P2 : maxEligibleCandidate(T,P2,CR2) } > 0,
   #count { P3 : eligibleToBePresident(T,P3,CR3) } > 0. 
*%


%#show presidentReadable/3.

%#show president/3.
%#show eligible/3.
%#show maxEligibleCandidate/3.
%#show maxEligible/2.
%#show eligibleToBePresident/3.
%#show presidentNeedsToBeFromComission/1.
%#show sameSectionAsMainEx/2.
%#show sameSectionAsSupervisor/2.

% --- alias for readability: president chosen earlier has form president(T,P,CR) ---
pres(T,P) :- president(T,P,_).

% consider only department professors
isProf(P) :- prof(P,_,_,_).

% counts for each role (only for professors in the department)
count_pres(P,NP) :- isProf(P), NP = #count { T : pres(T,P) }.
count_main(P,NM) :- isProf(P), NM = #count { T : mainEx(T,P,_) }.
count_sup(P,NS)  :- isProf(P), NS = #count { T : thesis(T,P,_) }.

% effort: president -> 1, supervisor -> 1, main examiner -> 2
effort(P,E) :- count_pres(P,NP), count_main(P,NM), count_sup(P,NS), E = NP + 2*NM + NS.

% square each professor's effort
effort_sq(P,S) :- effort(P,E), S = E*E.

% minimize sum of squared efforts (equivalent to minimizing quadratic error)
#minimize { S : effort_sq(P,S) }.

% output format similar to problem statement: pres(t...,p...)
#show pres/2.
%#show hasMinEligibleRankForPresident/2.
