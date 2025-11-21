prof(p1, full, secA, 1).   % commission
prof(p2, associate, secB, 0).
prof(p3, assistant, secC,0).

thesis(t1, p200, 1). % external supervisor & company thesis
mainEx(t1, p2, associate). % examiner not in commission
coSup(t1, p3).
% Only 1 model where p1 is president of t1