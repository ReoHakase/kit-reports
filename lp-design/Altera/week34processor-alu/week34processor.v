`define MASK_DIN 8'b00000001
`define MASK_A 8'b00000010
`define MASK_G 8'b00000100
// `define MASK_ALU 8'b00001000
`define MASK_R0 8'b00010000
`define MASK_R1 8'b00100000
`define MASK_R2 8'b01000000
`define MASK_R3 8'b10000000

module mux8to1(S, O, I0, I1, I2, I3, I4, I5, I6, I7);
	parameter N = 8; // ビット幅
	input [N-1:0] I0, I1, I2, I3, I4, I5, I6, I7;
	input [7:0] S; // 選択信号
	output reg [N-1:0] O;
	always @(*) begin
		case(S)
			8'b00000001: O = I0;
			8'b00000010: O = I1;
			8'b00000100: O = I2;
			8'b00001000: O = I3;
			8'b00010000: O = I4;
			8'b00100000: O = I5;
			8'b01000000: O = I6;
			8'b10000000: O = I7;
			default: O = {N{1'bx}};
		endcase
	end
endmodule

module register(Clk, D, Q, Reset, Enable);
  parameter N = 1; // D, Qのビット幅
  input Clk, Reset, Enable;
  input [N-1:0] D;
  output reg [N-1:0] Q;
  always @(posedge Clk )
    if(Reset)
      Q <= 0;
    else if(Enable)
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
      full_adder full_adder_inst(
        .A(A[i]),
        .B(Mode ? ~B[i] : B[i]),
        .Cin(C[i]),
        .S(S[i]),
        .Cout(C[i+1])
      );
    end
  endgenerate
  assign OF = C[N] ^ C[N-1]; // 符号あり整数
endmodule

module calculator(Clk, Resetn, DIN, S, Enable, ALUMode, A, G, R0, R1, R2, R3, Bus);
  parameter N = 8; // DIN, R0, R1, R2, R3のビット幅
  input Clk, Resetn, ALUMode;
  input [N-1:0] DIN;
  input [7:0] S, Enable;
  output [N-1:0] A, G, R0, R1, R2, R3, Bus;

  wire [N-1:0] Result;
  wire OF, Cout_temp;

  // マクロの通りに並べる！
  mux8to1 #(N) mux(
    .S(S),
    .O(Bus),
    .I0(DIN),
    .I1(A),
    .I2(G),
    .I3({N{1'bx}}),
    .I4(R0),
    .I5(R1),
    .I6(R2),
    .I7(R3)
  );

  register #(N) reg_R0(
    .Clk(Clk),
    .D(Bus),
    .Q(R0),
    .Reset(!Resetn),
    .Enable(|(Enable & `MASK_R0))
  );
  register #(N) reg_R1(
    .Clk(Clk),
    .D(Bus),
    .Q(R1),
    .Reset(!Resetn),
    .Enable(|(Enable & `MASK_R1))
  );
  register #(N) reg_R2(
    .Clk(Clk),
    .D(Bus),
    .Q(R2),
    .Reset(!Resetn),
    .Enable(|(Enable & `MASK_R2))
  );
  register #(N) reg_R3(
    .Clk(Clk),
    .D(Bus),
    .Q(R3),
    .Reset(!Resetn),
    .Enable(|(Enable & `MASK_R3))
  );

  register #(N) reg_A(
    .Clk(Clk),
    .D(Bus),
    .Q(A),
    .Reset(!Resetn),
    .Enable(|(Enable & `MASK_A))
  );
  ripple_carry_addsub #(N) addsub(
    .A(A),
    .B(Bus),
    .S(Result),
    .Cout(Cout_temp),
    .Mode(ALUMode)
  );
  assign OF = Cout_temp;
  register #(N) reg_G(
    .Clk(Clk),
    .D(Result),
    .Q(G),
    .Reset(!Resetn),
    .Enable(|(Enable & `MASK_G))
  );

endmodule

module week34processor(Clk, Resetn, DIN, S, Enable, ALUMode, A, G, R0, R1, R2, R3, Bus);
  input Clk, Resetn, ALUMode;
  input [7:0] DIN;
  input [7:0] S;
  input [7:0] Enable;
  output [7:0] A, G, R0, R1, R2, R3;
  output [7:0] Bus;
  calculator #(8) calculator(
    .Clk(Clk),
    .Resetn(Resetn),
    .DIN(DIN),
    .S(S),
    .Enable(Enable),
    .ALUMode(ALUMode),
    .A(A),
    .G(G),
    .R0(R0),
    .R1(R1),
    .R2(R2),
    .R3(R3),
    .Bus(Bus)
  );
endmodule