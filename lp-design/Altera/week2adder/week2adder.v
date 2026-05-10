// adder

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

module week2adder(A, B, Cin, S, Cout);
  input A, B, Cin;
  output S, Cout;
  assign S = A ^ B ^ Cin;
  assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule

/**
* Mode=0: S = A + B
* Mode=1: S = A - B
*/
module ripple_carry_addsub(A, B, S, OF, Mode);
  parameter N = 8; // A, B, Sのビット幅
  input [N-1:0] A, B;
  input Mode;
  output [N-1:0] S;
  output OF;
  wire [N:0] C;
  assign C[0] = Mode ? 1'b1 : 1'b0;
  genvar i;
  generate
    for(i = 0; i < N; i = i + 1) begin : gen_adders
      full_adder full_adder_inst(A[i], Mode ? ~B[i] : B[i], C[i], S[i], C[i+1]);
    end
  endgenerate
  assign OF = C[N] ^ C[N-1];
endmodule
