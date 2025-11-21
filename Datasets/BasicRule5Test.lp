prof(p1, assistant, secA,0).
prof(p2, associate, secB,0).
prof(p3, full, secC,0).

thesis(t1, p1, 0).
mainEx(t1, p2, associate).

% Only 1 model where p1 is president of t1, others professors have low rank.
