#include <stdio.h>

// 最大公約数をユークリッドの互除法で求める関数
int gcd(int a, int b) {
  while (b != 0) {
    int r = a % b;
    a = b;
    b = r;
  }
  return a;
}

// 繰り返し二乗法によるべき剰余計算: base^exp mod mod を計算
int mod_pow(int base, int exp, int mod) {
  int result = 1;
  base %= mod;  // 最初に base を mod で割った余りにしておく

  while (exp > 0) {
    // exp の最下位ビットが 1 のとき result に base を掛ける
    if (exp & 1) {
      result = (result * base) % mod;
    }
    // base を二乗して次の桁の準備をする
    base = (base * base) % mod;
    // exp を 1 ビット右シフト（2 で割る）
    exp >>= 1;
  }
  return result;
}

// 拡張ユークリッドの互除法
// a*x + b*y = gcd(a, b) を満たす x, y と gcd を求める
int extended_gcd(int a, int b, int *x, int *y) {
  if (b == 0) {
    // b = 0 のとき gcd(a,0)=a, そのときの係数は x=1, y=0
    *x = 1;
    *y = 0;
    return a;
  }
  int x1, y1;
  int g = extended_gcd(b, a % b, &x1, &y1);
  // 一つ下の再帰から戻ってきた係数 (x1, y1) から (x, y) を計算する
  *x = y1;
  *y = x1 - (a / b) * y1;
  return g;
}

// 逆元を求める関数: a の mod における逆元 a^{-1} (mod mod) を返す
// gcd(a, mod) = 1 のときにのみ存在する
int mod_inverse(int a, int mod) {
  int x, y;
  int g = extended_gcd(a, mod, &x, &y);
  if (g != 1) {
    // 逆元が存在しない場合（RSA の設定では基本的に起こらない）
    return -1;
  }
  int inv = x % mod;
  if (inv < 0) {
    inv += mod;
  }
  return inv;
}

int main(void) {
  // 学籍番号（この問題では固定：23122505）
  int student_id = 23122505;

  // 問題文で与えられた素数表 P_a, Q_b
  int P[10] = {13, 19, 29, 37, 43, 53, 61, 71, 79, 89};
  int Q[11] = {11, 17, 23, 31, 41, 47, 59, 67, 73, 83, 97};

  // 学籍番号の下 3 桁から a, b を計算する
  int last3 = student_id % 1000;  // 例：505
  int a = last3 % 10;             // a = 下3桁を 10 で割った余り
  int b = last3 % 11;             // b = 下3桁を 11 で割った余り

  // 表から p, q を選ぶ
  int p = P[a];
  int q = Q[b];

  // RSA の基本パラメータ n, φ(n) を計算
  int n = p * q;                // n = p * q （最大でも 97*89 < 10000）
  int phi = (p - 1) * (q - 1);  // φ(n) = (p-1)(q-1)

  // 公開指数 e（ここでは gcd(e, φ(n)) = 1 を満たす 5 を使う）
  int e = 5;

  // 秘密指数 d = e^{-1} mod φ(n) を計算（拡張ユークリッドで求めた逆元）
  int d = mod_inverse(e, phi);

  printf("=== RSA パラメータの計算 ===\n");
  printf("学籍番号\t\t\t: %d\n", student_id);
  printf("下3桁 (ID %% 1000)\t\t: %d\n", last3);
  printf("a = 下3桁 %% 10\t\t\t: %d\n", a);
  printf("b = 下3桁 %% 11\t\t\t: %d\n", b);
  printf("p = P[a]\t\t\t: %d\n", p);
  printf("q = Q[b]\t\t\t: %d\n", q);
  printf("n = p * q\t\t\t: %d\n", n);
  printf("phi = (p-1)(q-1)\t\t: %d\n", phi);
  printf("公開指数 e\t\t\t: %d\n", e);
  printf("秘密指数 d\t\t\t: %d\n\n", d);

  // (1) M = 127 の暗号化・復号（教科書どおりの RSA）
  int M = 127;                    // 平文 M
  int C1 = mod_pow(M, e, n);      // 暗号文 C1 = M^e mod n
  int M_dec = mod_pow(C1, d, n);  // 復号 M_dec = C1^d mod n

  printf("=== (1) 教科書 RSA による M = 127 の暗号化と復号 ===\n");
  printf("平文 M\t\t\t\t: %d\n", M);
  printf("暗号文 C1 = M^e mod n\t\t: %d\n", C1);
  printf("復号結果 M_dec = C1^d mod n\t: %d\n\n", M_dec);

  // (2) C = 101 の復号を中国剰余定理で行う
  int C2 = 101;  // 与えられた暗号文 C = 101

  // 縮小指数:
  // dp = d mod (p-1), dq = d mod (q-1)
  // フェルマーの小定理より，指数はそれぞれ (p-1), (q-1)
  // で割った余りだけ見ればよい
  int dp = d % (p - 1);
  int dq = d % (q - 1);

  // 法 p, 法 q で別々に復号する
  int Mp = mod_pow(C2, dp, p);  // Mp = C2^dp mod p
  int Mq = mod_pow(C2, dq, q);  // Mq = C2^dq mod q

  printf("=== (2) C = 101 の CRT を用いた復号 ===\n");
  printf("暗号文 C2\t\t\t: %d\n", C2);
  printf("dp = d mod (p-1)\t\t: %d\n", dp);
  printf("dq = d mod (q-1)\t\t: %d\n", dq);
  printf("Mp = C2^dp mod p\t\t: %d\n", Mp);
  printf("Mq = C2^dq mod q\t\t: %d\n", Mq);

  // p の q における逆元 p^{-1} (mod q) を求める
  int inv_p_mod_q = mod_inverse(p, q);

  // (Mq - Mp) を mod q で計算（負の場合は q を足して正にする）
  int t = (Mq - Mp) % q;
  if (t < 0) {
    t += q;
  }
  // t = (Mq - Mp) * p^{-1} mod q
  t = (t * inv_p_mod_q) % q;

  // 最終的な平文 M2 = Mp + p * t (mod n)
  int M2 = Mp + p * t;
  M2 %= n;

  printf("p の逆元 (p^{-1} mod q)\t\t: %d\n", inv_p_mod_q);
  printf("CRT で求めた係数 t\t\t: %d\n", t);
  printf("CRT による復号結果 M2\t\t: %d\n", M2);

  return 0;
}
