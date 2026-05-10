#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
subject: "2025年度 プログラミング言語論",
title: "課題 プログラミングスタイル",
authors: (
  (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
),
)

#set par(first-line-indent: (amount: 1em, all: true))

= 関数型(に近い)プログラミング

TypeScript で関数型志向の設計を採るとき、私が重視するスタイルは、純粋関数を中心に据えて副作用を入出力の境界へ押し込めること、不変データで状態遷移を表現すること、そして代数的データ型と網羅性チェックで仕様を型に埋め込むことの三つである。まず純粋関数を核に置くと、テストが簡単になり、振る舞いが予想しやすくなり、並列実行やリトライにも強くなる。入出力や時刻、乱数、ログ出力などの副作用はアプリケーションの端に集約し、ドメインロジックは副作用から切り離して保つ。たとえば税込み金額の計算は純粋関数として記述し、標準出力や引数処理といった副作用は外側で行う。

#figure(
caption: "純粋関数と副作用の分離",
sourcecode(```ts
// 純粋：副作用なし
export const withTax = (price: number, rate: number) => price * (1 + rate);

// 副作用は境界に集約
export async function main(): Promise<void> {
const price = Number(process.argv[2] ?? 0);
const total = withTax(price, 0.1);
console.log(total);
}
```),
)<PureFunctionExample>

次にデータは不変（immutable）として扱い、更新はコピーと構造的共有で表現する。不変にすると「どこで値が変わったのか」を追いやすく、時間的な競合や思わぬ横漏れを避けられる。さらに参照透過性が保ちやすくなるため、純粋関数中心の設計とも整合的であり、React など差分ベースの UI レンダリングとも相性が良い(私はフロントエンドエンジニアなので結構大事)。TypeScript では `readonly` や読み取り専用配列、オブジェクトスプレッドで安全に書ける。

#figure(
caption: "不変なデータ構造",
sourcecode(```ts
type Cart = Readonly<{
items: ReadonlyArray<{ id: string; qty: number }>;
}>;

export const addItem = (cart: Cart, id: string, qty = 1): Cart => ({
...cart,
items: [...cart.items, { id, qty }],
});

const initial: Cart = { items: [] } as const;
const next = addItem(initial, "A", 2); // initial は不変のまま
```),
)<ImmutableDataExample>

最後に、代数的データ型（algebraic data type; ADT：直和型と直積型の組み合わせで状態空間を正確に表現する型）と網羅性チェック（exhaustiveness checking：すべての変種を必ず処理していることを型で検査する仕組み）を用いて、「表現できない状態は型で禁止する」という方針を貫く。結果として実行時例外の多くをコンパイル時にあぶり出せるし、仕様変更時にはコンパイラが影響箇所を指し示すので変更が怖くない。下の例では成功と失敗を直和で表現し、`switch` の網羅性を `never` で担保する。例外や `null` に依存せず、失敗理由が列挙的に明示されるため、呼び出し元のハンドリングも読みやすくなる。(Rustみたい)

#figure(
caption: "代数的データ型と網羅性チェック",
sourcecode(```ts
type Ok<T>  = { tag: "Ok";  value: T };
type Err<E> = { tag: "Err"; error: E };
type Result<T, E> = Ok<T> | Err<E>;

const ok  = <T>(value: T): Result<T, never> => ({ tag: "Ok", value });
const err = <E>(error: E): Result<never, E> => ({ tag: "Err", error });

export function parsePort(s: string): Result<number, "NaN" | "Range"> {
const n = Number(s);
if (!Number.isInteger(n)) return err("NaN");
return 0 < n && n < 65536 ? ok(n) : err("Range");
}

export function startServer(s: string): string {
const r = parsePort(s);
switch (r.tag) {
  case "Ok":  return `listen:${r.value}`;
  case "Err": return r.error === "NaN" ? "invalid number" : "out of range";
  default: {
    const _exhaustive: never = r; // 将来 tag を増やしたらここで型エラー
    return _exhaustive;
  }
}
}
```),
)<AlgebraicDataTypeExample>
