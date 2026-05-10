A = [ ...
    0 0 1 0
    0 0 0 1
    0 -3.98 -14.7 0
    0 45.2 48.3 0
];

B = [ ...
    0
    0
    3.29
    -10.8
];

 Q = [ ...
    4000 0 0 0
     0 80 0 0
    0 0 60 0
    0 0 0 7
];
R = [3];

// 正であることを確認する
spec(Q)
spec(R)

B2 = B*inv(R)*B';

P = riccati(A,B2,Q,'c')

K = -inv(R)*B'*P

M = A+B*K;

lambda = spec(M);

re = real(lambda);    // 実部
im = imag(lambda);    // 虚部

clf;                  // 画面クリア
scatter(re, im);
xgrid(1);             // グリッド表示

xtitle("A+BKの固有値-極の複素平面プロット", "Re(λ)", "Im(λ)");


