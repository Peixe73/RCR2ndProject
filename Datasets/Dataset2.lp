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
thesis(t1, p1, 0).
thesis(t2, p1, 0).
thesis(t3, p1, 0).

% CoSups
coSup(t1, p2).
coSup(t2, p2).
coSup(t3, p2).

% Main Examiners
mainEx(t1, p13, full).
mainEx(t2, p3, full).
mainEx(t3, p14, assistant).

% Neste teste, testo a 1ª, 2ª e a 5ª. No entanto caso particular da 2ª onde apenas o supervisor é do departamento.
% Respostas P9 e P12 para cada thesis.
