% Professors
prof(p1, full, s1, 1).
prof(p2, associate, s1, 0).
prof(p3, assistant, s2, 1).
prof(p4, full, s2, 0).

% Limits on number of presidencies
limit(p1, 2).
limit(p2, 1).
limit(p3, 1).
limit(p4, 2).

% Theses
thesis(t1, p2, 0).  % supervisor p2
thesis(t2, p3, 1).  % supervisor p3, company thesis

% Co-supervisors
coSup(t1, p3).
coSup(t2, p4).

% Main Examiners
mainEx(t1, p4, full).
mainEx(t2, p1, full).

% Expected president assignment:
% t1: eligible presidents are p1, p4 (p2 is supervisor, p3 is co-sup)
% t2: eligible presidents are p1, p2, p4 (p3 is supervisor)
% t2 is company thesis, supervisor p3 not in department? No, p3 is in department, so rule 4 does not apply.
