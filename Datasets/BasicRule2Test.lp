prof(p1, full, secA, 0).
prof(p2, associate, secA, 0).  % same section
prof(p3, assistant, secB, 0).  % valid choice

thesis(t1, p2, 0).     % supervisor from secA
mainEx(t1, p1, full).  % examiner also secA

% Only 1 model where p3 is president of t1