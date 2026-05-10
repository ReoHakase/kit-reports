// 行列 A の定義
A = [ ...
   0     0    1     0; 
   0     0    0     1; 
   0  -3.98 -14.7   0;
   0   45.2  48.3   0 
];

// 行列 B の定義
B = [ ...
   0
   0
   3.29
   -10.8
];

// 行列 C の定義
C = [ ...
   1  0  0  0;
   0  1  0  0
];

// 可制御性行列 M_c
Mc = B;
for k = 1:size(A,1)-1
    Mc = [Mc, A^k * B];
end

// 可観測性行列 M_o
Mo = C;
for k = 1:size(A,1)-1
    Mo = [Mo; C * A^k];
end

// 安定性
eigsA = spec(A)
maxRe = max(real(eigsA))

// 結果表示
disp(Mo, "可観測性行列 M_o:");
r = rank(Mo);
mprintf("rank(M_o) = %d\n", r);

disp(Mc, "可制御性行列 M_c:");
r = rank(Mc);
mprintf("rank(M_c) = %d\n", r);

disp(eigsA, "システム A の固有値 λ_i:");

// 可観測性の判定
if r == size(A,1) then
    mprintf("→ 系は可観測 (rank = %d = %d)\n", r, size(A,1));
else
    mprintf("→ 系は不可観測 (rank = %d < %d)\n", r, size(A,1));
end

// 可制御性の判定
if r == size(A,1) then
    mprintf("→ 系は可制御 (rank = %d = %d)\n", r, size(A,1));
else
    mprintf("→ 系は不可制御 (rank = %d < %d)\n", r, size(A,1));
end

// 安定性の判定
if maxRe < 0 then
    mprintf("→ 系は内部安定（漸近安定）です（max Re(λ_i)=%f < 0）\n", maxRe);
else
    mprintf("→ 系は内部不安定です（max Re(λ_i)=%f ≥ 0）\n", maxRe);
end
