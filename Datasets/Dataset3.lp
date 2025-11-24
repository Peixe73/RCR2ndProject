% Professors (Every Type That I can Think Of)
prof(p1, assistant, section1, 0).
prof(p2, associate, section1, 0).
prof(p3, full, section1, 0).
prof(p4, assistant, section1, 1).
prof(p5, associate, section1, 1).
prof(p6, full, section1, 1).
prof(p7, assistant, section2, 0).
prof(p8, associate, section2, 0).
prof(p9, full, section2, 0).
prof(p10, assistant, section2, 1).
prof(p11, associate, section2, 1).
prof(p12, full, section2, 1).

% Limits (Currently don't care)
limit(p2, 10).

% Theses
thesis(t1, p13, 0).
thesis(t2, p14, 1).
thesis(t3, p15, 0).

% CoSups
coSup(t1, p2).
coSup(t2, p2).
coSup(t3, p2).

% Main Examiners
mainEx(t1, p16, full).
mainEx(t2, p17, assistant).
mainEx(t3, p6, associate).

% Neste teste, testo a 1ª, 2ª, 4ª e 5ª. Testes sobre casos onde nem o S ou ME é do departamento, ou onde apenas o ME é do departamento (t3). Acho que está a falhar a 4ª Condição. Uma vez que a segunda tese só deveria de eleger presidentes que estejam na commisão, ou seja, p4,p5,p6,p10,11,p12. Corrigi no juries1New1.lp, no entanto este tb erra no sample.
% showEligible(t1,p1,1), showEligible(t1,p3,3), showEligible(t1,p4,1), showEligible(t1,p5,2), showEligible(t1,p6,3), showEligible(t1,p7,1), showEligible(t1,p8,2), showEligible(t1,p9,3), showEligible(t1,p10,1), showEligible(t1,p11,2), showEligible(t1,p12,3)
% showEligible(t2,p1,1), showEligible(t2,p3,3), showEligible(t2,p4,1), showEligible(t2,p5,2), showEligible(t2,p6,3), showEligible(t2,p7,1), showEligible(t2,p8,2), showEligible(t2,p9,3), showEligible(t2,p10,1), showEligible(t2,p11,2), showEligible(t2,p12,3)
% showEligible(t3,p1,1), showEligible(t3,p3,3), showEligible(t3,p4,1), showEligible(t3,p5,2), showEligible(t3,p7,1), showEligible(t3,p8,2), showEligible(t3,p9,3), showEligible(t3,p10,1), showEligible(t3,p11,2), showEligible(t3,p12,3)
