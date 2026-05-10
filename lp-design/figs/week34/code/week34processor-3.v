`define ENABLE_MASK_DIN 8'b00000001
`define ENABLE_MASK_A   8'b00000010
`define ENABLE_MASK_G   8'b00000100
`define ENABLE_MASK_IR  8'b00001000
`define ENABLE_MASK_R0  8'b00010000
`define ENABLE_MASK_R1  8'b00100000
`define ENABLE_MASK_R2  8'b01000000
`define ENABLE_MASK_R3  8'b10000000

`define OPCODE_MV  3'b000
`define OPCODE_MVI 3'b001
`define OPCODE_ADD 3'b010
`define OPCODE_SUB 3'b011

`define IR_R0 2'b00
`define IR_R1 2'b01
`define IR_R2 2'b10
`define IR_R3 2'b11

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

module calculator(Clk, Resetn, DIN, S, Enable, ALUMode, A, G, IR, R0, R1, R2, R3, Bus);
  parameter N = 8; // DIN, R0, R1, R2, R3のビット幅
  input Clk, Resetn, ALUMode;
  input [N-1:0] DIN;
  input [6:0] IR;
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
    .I3({1'b0, IR}),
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
    .Enable(|(Enable & `ENABLE_MASK_R0))
  );
  register #(N) reg_R1(
    .Clk(Clk),
    .D(Bus),
    .Q(R1),
    .Reset(!Resetn),
    .Enable(|(Enable & `ENABLE_MASK_R1))
  );
  register #(N) reg_R2(
    .Clk(Clk),
    .D(Bus),
    .Q(R2),
    .Reset(!Resetn),
    .Enable(|(Enable & `ENABLE_MASK_R2))
  );
  register #(N) reg_R3(
    .Clk(Clk),
    .D(Bus),
    .Q(R3),
    .Reset(!Resetn),
    .Enable(|(Enable & `ENABLE_MASK_R3))
  );

  register #(N) reg_A(
    .Clk(Clk),
    .D(Bus),
    .Q(A),
    .Reset(!Resetn),
    .Enable(|(Enable & `ENABLE_MASK_A))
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
    .Enable(|(Enable & `ENABLE_MASK_G))
  );

endmodule

module control_unit(Clk, Resetn, Run, IR, Enable, S, ALUMode, Done, current_state);
  input Clk, Resetn, Run;
  input [6:0] IR;
  output reg [7:0] Enable;
  output reg [7:0] S;
  output reg ALUMode;
  output reg Done;
  output reg [1:0] current_state;

  parameter T0 = 2'b00, T1 = 2'b01, T2 = 2'b10, T3 = 2'b11;
  reg [1:0] next_state;

  wire [2:0] OpCode;
  wire [1:0] Rx, Ry;
  assign OpCode = IR[6:4];
  assign Rx = IR[3:2];
  assign Ry = IR[1:0];

  reg [7:0] Rx_mask, Ry_mask;

  // Rx, Ry デコーダ
  always @(*) begin
    case(Rx)
      2'b00: Rx_mask = `ENABLE_MASK_R0;
      2'b01: Rx_mask = `ENABLE_MASK_R1;
      2'b10: Rx_mask = `ENABLE_MASK_R2;
      2'b11: Rx_mask = `ENABLE_MASK_R3;
    endcase
    case(Ry)
      2'b00: Ry_mask = `ENABLE_MASK_R0;
      2'b01: Ry_mask = `ENABLE_MASK_R1;
      2'b10: Ry_mask = `ENABLE_MASK_R2;
      2'b11: Ry_mask = `ENABLE_MASK_R3;
    endcase
  end

  // 状態遷移 (順序回路)
  always @(posedge Clk) begin
    if(!Resetn)
      current_state <= T0;
    else
      current_state <= next_state;
  end

  // 次状態決定 (組み合わせ回路)
  always @(current_state or Run or OpCode) begin
    case(current_state)
      T0: next_state = (Run) ? T1 : T0;
      T1: begin
        if(OpCode == `OPCODE_MV || OpCode == `OPCODE_MVI) // mv, mvi
          next_state = T0;
        else // add, sub
          next_state = T2;
      end
      T2: next_state = T3;
      T3: next_state = T0;
      default: next_state = T0;
    endcase
  end

  // 出力制御 (組み合わせ回路)
  always @(*) begin
    Enable = 8'b0;
    S = 8'b0;
    ALUMode = 1'b0;
    Done = 1'b0;

    case(current_state)
      T0: begin
        if(Run) Enable = `ENABLE_MASK_IR;
      end
      T1: begin
        case(OpCode)
          `OPCODE_MV: begin // mv Rx, Ry
            S = Ry_mask;
            Enable = Rx_mask;
            Done = 1'b1;
          end
          `OPCODE_MVI: begin // mvi Rx, D
            S = `ENABLE_MASK_DIN;
            Enable = Rx_mask;
            Done = 1'b1;
          end
          `OPCODE_ADD, `OPCODE_SUB: begin // add, sub
            S = Rx_mask;
            Enable = `ENABLE_MASK_A;
          end
        endcase
      end
      T2: begin
        case(OpCode)
          `OPCODE_ADD: begin // add
            S = Ry_mask;
            Enable = `ENABLE_MASK_G;
          end
          `OPCODE_SUB: begin // sub
            S = Ry_mask;
            Enable = `ENABLE_MASK_G;
            ALUMode = 1'b1;
          end
        endcase
      end
      T3: begin
        // add/sub 完了
        S = `ENABLE_MASK_G;
        Enable = Rx_mask;
        Done = 1'b1;
      end
    endcase
  end
endmodule

module week34processor(Clk, Resetn, Run, DIN, Done, A, G, R0, R1, R2, R3, Bus, current_state, Enable, IR_out);
  input Clk, Resetn, Run;
  input [7:0] DIN;
  output Done;
  output [7:0] A, G, R0, R1, R2, R3, Bus;
  output [1:0] current_state;
  output [7:0] Enable;
  output [6:0] IR_out;

  wire [7:0] S;
  wire ALUMode;
  register #(7) ir_reg(
    .Clk(Clk),
    .D(DIN[6:0]),
    .Q(IR_out),
    .Reset(!Resetn),
    .Enable(|(Enable & `ENABLE_MASK_IR))
  );

  control_unit control_unit(
    .Clk(Clk),
    .Resetn(Resetn),
    .Run(Run),
    .IR(IR_out),
    .Enable(Enable),
    .S(S),
    .ALUMode(ALUMode),
    .Done(Done),
    .current_state(current_state)
  );

  calculator #(8) calculator(
    .Clk(Clk),
    .Resetn(Resetn),
    .DIN(DIN),
    .S(S),
    .Enable(Enable),
    .ALUMode(ALUMode),
    .A(A),
    .G(G),
    .IR(IR_out),
    .R0(R0),
    .R1(R1),
    .R2(R2),
    .R3(R3),
    .Bus(Bus)
  );
endmodule