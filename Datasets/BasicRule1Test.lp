% ---- Professors ----
prof(p1, full, secA, 0).
prof(p2, associate, secB, 0).
prof(p3, assistant, secC, 0).

% ---- Theses ----
thesis(t1, p1, 0).          % p1 supervisor
coSup(t1, p2).              % p2 co-supervisor
mainEx(t1, p3, assistant).  % p3 main examiner
% É suposto não haver modelos, pois todos os professores estão envolvidos com a tese t1, logo nenhum pode ser presidente.
