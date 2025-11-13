%* Small Dataset (sample5.lp) *%

prof(p100,full,section2,0).
prof(p101,assistant,section3,0).
limit(p101,0).
prof(p102,associate,section2,0).
prof(p103,assistant,section2,0).
prof(p104,full,section2,0).
prof(p105,associate,section3,0).
prof(p106,assistant,section1,0).
prof(p107,assistant,section3,0).
prof(p108,assistant,section2,0).
limit(p108,0).
prof(p109,assistant,section2,0).
prof(p110,assistant,section2,0).
prof(p111,associate,section1,0).
prof(p112,associate,section1,1).
prof(p113,full,section3,0).
limit(p113,2).
prof(p114,associate,section2,0).
prof(p115,associate,section1,0).
prof(p116,associate,section3,0).
prof(p117,associate,section1,0).
prof(p118,full,section2,0).
prof(p119,associate,section2,1).
prof(p120,assistant,section3,0).
prof(p121,associate,section3,1).
prof(p122,assistant,section3,0).
prof(p123,full,section3,0).
limit(p123,0).
prof(p124,assistant,section1,0).
limit(p124,0).
prof(p125,assistant,section2,1).
prof(p126,associate,section2,0).
prof(p127,assistant,section1,0).
prof(p128,assistant,section2,0).
prof(p129,associate,section2,1).
prof(p130,assistant,section2,0).
prof(p131,full,section1,1).
prof(p132,full,section2,0).
prof(p133,assistant,section3,0).
prof(p134,associate,section1,0).
prof(p135,assistant,section3,1).
prof(p136,assistant,section2,0).
prof(p137,assistant,section1,0).
limit(p137,0).
prof(p138,assistant,section1,0).
prof(p139,assistant,section2,0).
prof(p140,assistant,section3,0).
prof(p141,associate,section2,1).
prof(p142,associate,section2,0).
prof(p143,assistant,section1,0).

thesis(t10000,p146,1).
coSup(t10000,p125).
thesis(t10001,p147,1).
coSup(t10001,p120).
thesis(t10002,p136,0).
thesis(t10003,p103,0).
thesis(t10004,p148,1).
coSup(t10004,p118).

mainEx(t10000,p136,assistant).
mainEx(t10001,p140,assistant).
mainEx(t10002,p162,assistant).
mainEx(t10003,p163,assistant).
mainEx(t10004,p133,assistant).

%* Solution Begins Here *%


%* Existing Facts *%

%* Prof(idProf, category, section, isInScientificCommission) *%
%* Limit(idProf, maxThesis) *%
%* Thesis(idThesis, idProf, isRealizedCompany) *%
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

%* 1 -> Clearly, neither the supervisor (or any of the co-supervisors) nor the main examiner of a thesis can be president of the same thesis. *%
%This means that for each thesis, theres only one president, so Thesis should be the first parameter and not professor.
1 { president(T,P,CR) : prof(P,C,_,_), categoryRank(C, CR) } 1 :- thesis(T,_,_).

%* Showing the category of the president, instead of the raw number of the rank of the respective category (Still needs Tweaking, not showing all models) *%
% presidentReadable(T,P,C) :- president(T,P,CR), categoryRank(C,CR).

:- president(T,P,CR), thesis(T,S,_), P = S.
:- president(T,P,CR), coSup(T,C), P = C.
:- president(T,P,CR), mainEx(T,E,_), P = E.

%* 2 -> If the supervisor or the main examiner are from the department, then the president must not be from the same section of the department *%

%* First Try (No Answers) *%
%* consideration2 :- thesis(T,S,_), mainEx(T,E,_), prof(S,_,SecS,_), prof(E,_,SecE,_), SecS = SecE, president(P,T,CR), prof(P,_,SecP,_), SecP != SecS.
:- not consideration2. *%

%* Second Try (Dividing the Expression because of "OR")*%
:- thesis(T,S,_), president(T,P,CR), prof(S,_,SecS,_), prof(P,_,SecP,_), SecP = SecS.
:- thesis(T,_,_), mainEx(T,E,_), president(T,P,CR), prof(E,_,SecE,_), prof(P,_,SecP,_), SecP = SecE.	 

%* 3 -> Some professors have a limit of the number of theses they can be assigned to as president. *%
%* Need to probably test edge cases like limit(P, 0) *%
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
:- president(T,P,CRP), thesis(T, S,_), prof(S,CS,_,_), categoryRank(CS, CRS), CRP < CRS.
:- president(T,P,CRP), thesis(T,_,_), mainEx(T,E,_), prof(E,CE,_,_), categoryRank(CE, CRE), CRP < CRE.

% Now, we also need to pick the president with the highest category possible for each thesis.
% 1st Try -> We do this by maximizing the global category rank of all the selected presidents. Probably not desired.
%#maximize { CR,T,P : president(T,P,CR) }.

%* 2nd Try -> Highest Rank per thesis*%
%* This means that we first need to define the professors eligible for each thesis. Maybe not efficient, because we do the max for every possible case *%
%maxRank(T,MaxR) :- MaxR = #max { CR : prof(P,C,_,_), categoryRank(C,CR), not thesis(T,P,_), not coSup(T,P), not mainEx(T,P,_) }, thesis(T,_,_).
%:- president(T,P,CR), maxRank(T,MaxR), CR < MaxR.

%* 3rd Try -> Highest Rank per Thesis (same concept, but trying to refute all possible cases where there exist another case better than the ones we have) *%
higherRankAvailable(T) :- president(T,_,CR), prof(P2,C2,_,_), categoryRank(C2,CR2), CR2 > CR, not thesis(T,P2,_), not coSup(T,P2), not mainEx(T,P2,_).

:- higherRankAvailable(T).

%#show presidentReadable/3.

%Group 1 Ends, Group 2 Begins

#show president/3.