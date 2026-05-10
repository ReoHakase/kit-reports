// multiplier

module register(Clk, D, Q, Reset);
  parameter N = 1; // D, Qのビット幅
  input Clk, Reset;
  input [N-1:0] D;
  output reg [N-1:0] Q;
  always @(posedge Clk)
    if(Reset)
      Q <= 0;
    else
      Q <= D;
endmodule

module full_adder(A, B, Cin, S, Cout);
  input A, B, Cin;
  output S, Cout;
  assign S = A ^ B ^ Cin;
  assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule

/**
* Mode=0: S = A + B
* Mode=1: S = A - B
*/
module ripple_carry_addsub(A, B, S, Cout, Mode);
  parameter N = 8; // A, B, Sのビット幅
  input [N-1:0] A, B;
  input Mode;
  output [N-1:0] S;
  output Cout;
  wire [N:0] C;
  assign C[0] = Mode ? 1'b1 : 1'b0;
  genvar i;
  generate
    for(i = 0; i < N; i = i + 1) begin : gen_adders
      full_adder full_adder_inst(A[i], Mode ? ~B[i] : B[i], C[i], S[i], C[i+1]);
    end
  endgenerate
  assign Cout = C[N]; // 符号なし整数
endmodule

module multiplier(A, B, P);
  parameter N = 8; // A, Bのビット幅
  input [N-1:0] A, B;
  output [2*N-1:0] P;
  
  // 部分積: pp[i] = A & {N{B[i]}}
  wire [N-1:0] pp [0:N-1];
  
  // sum[i]: i段目の加算結果（Nビット和 + 1ビットキャリー = N+1ビット）
  wire [N:0] sum [0:N-1];
  
  genvar i;
  
  // 部分積の生成
  generate
    for(i = 0; i < N; i = i + 1) begin : gen_pp
      assign pp[i] = A & {N{B[i]}};
    end
  endgenerate
  
  // 段0: 最初の部分積をそのまま格納（加算なし）
  assign sum[0] = {1'b0, pp[0]};
  assign P[0] = sum[0][0];
  
  // 段1〜N-1: 前段の結果の上位Nビットと現在の部分積を加算
  generate
    for(i = 1; i < N; i = i + 1) begin : gen_adders
      wire [N-1:0] S;
      wire Cout;
      
      // pp[i] + sum[i-1]の上位Nビット（右シフトして1ビット揃える）
      ripple_carry_addsub #(N) adder(
        .A(pp[i]),
        .B(sum[i-1][N:1]),  // 前段の結果を右に1ビットシフト
        .S(S),
        .Cout(Cout),
        .Mode(1'b0)  // 加算モード
      );
      
      // 結果を格納: {Cout, S}
      assign sum[i] = {Cout, S};
      
      // 最下位ビットを出力に確定
      assign P[i] = sum[i][0];
    end
  endgenerate
  
  // 最終段の上位ビットを出力
  assign P[2*N-1:N] = sum[N-1][N:1];
endmodule


module week2multiplier(Clk, A, B, P);
  parameter N = 8; // A, Bのビット幅
  input [N-1:0] A, B;
  output [2*N-1:0] P;
  input Clk;

  wire [N-1:0] reg_A_out;
  wire [N-1:0] reg_B_out;
  wire [2*N-1:0] reg_P_in;
  register #(N) reg_A(Clk, A, reg_A_out, 1'b0);
  register #(N) reg_B(Clk, B, reg_B_out, 1'b0);
  register #(2*N) reg_P(Clk, reg_P_in, P, 1'b0);
  multiplier #(N) multiplier(reg_A_out, reg_B_out, reg_P_in);
endmodule
