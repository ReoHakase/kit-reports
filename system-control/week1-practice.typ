#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "システム・制御 第1週レポート",
  dates: ("2025年4月11日 (金)"),
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

様々な問題や事象を工学的に取り扱うとき，それらを
システムとして捉えて取り扱うという考え方は重要であ
る。また，制御はシステムの代表的な応用例の一つとし
て知られている。そこで本実習では，システムの最適化，
設計，解析，性能評価などの各手順を経験し，システム工
学的なセンスを養う。また，これを通じて，システムと制
御におけるいくつかの手法を体得する。
具体的には，まず線形最適化，システム，制御に関する
基礎的な実習を行う。次に，ベンチマーク的な問題であ
る倒立振子制御システムの設計を通して，より実践的な
実習を行う。これらを通して，上記の目的を達成する。

= 練習問題

== 練習問題1

#sourcecode[```
--> A1=[1 2 3; 4 5 6]

 A1 = [2x3 double]

   1.   2.   3.
   4.   5.   6.

--> A1(2,:)=2*A1(1,:)

 A1 = [2x3 double]

   1.   2.   3.
   2.   4.   6.
```]

== 練習問題2

#sourcecode[```
--> w=[3 8 6 2 10]

 w = [1x5 double]

   3.   8.   6.   2.   10.

--> sizeofw=size(w)

 sizeofw = [1x2 double]

   1.   5.

--> [_,A2]=max(w(1:sizeofw(2)-1))

 A2 = 

   2.
```]

== 練習問題3

#sourcecode[```
--> A=[0 0; 0 1]

 A = [2x2 double]

   0.   0.
   0.   1.

--> B=[2 0; 0 3]

 B = [2x2 double]

   2.   0.
   0.   3.

--> Q=diag([1 1])

 Q = [2x2 double]

   1.   0.
   0.   1.

--> R=Q

 R = [2x2 double]

   1.   0.
   0.   1.

--> B2=B*inv(R)*B'

 B2 = [2x2 double]

   4.   0.
   0.   9.

--> ricatti(A,B2,Q,'c')

未定義の変数: ricatti

--> riccati(A,B2,Q,'c')

 ans = [2x2 double]

   0.5   0.       
   0.    0.4624753

--> A3=riccati(A,B2,Q,'c')

 A3 = [2x2 double]

   0.5   0.       
   0.    0.4624753
```]

== 練習問題4

#sourcecode[```
--> x1=[-5:0.1:5];

--> x2=[-5:0.1:5];

--> x1m=x1'*ones(1,length(x2));

--> x2m=ones(length(x1),1)*x2;

--> y=exp(x1m)+exp(x2m);

--> plot3d(x1,x2,y)
```]

#image(
  "figs/exp.png",
)

== 練習問題5

#image(
  "figs/system.png",
)

#image(
  "figs/chart.png",
  width: 90%
)