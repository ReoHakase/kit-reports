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

`define MEMORY_ADDRESS_WIDTH 8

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

module processor(Clk, Resetn, Run, DIN, Done, A, G, R0, R1, R2, R3, Bus, current_state, Enable, IR_out);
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

// カウンタモジュール（メモリアドレス生成用）
module counter(MCLK, Resetn, addr);
  parameter ADDR_WIDTH = `MEMORY_ADDRESS_WIDTH;
  input MCLK;  // メモリクロック（立ち上がりエッジ）
  input Resetn;  // リセット（アクティブロー）
  output reg [ADDR_WIDTH-1:0] addr;

  // MCLKでカウント
  always @(posedge MCLK or negedge Resetn) begin
    if(!Resetn)
      addr <= {ADDR_WIDTH{1'b0}};
    else
      addr <= addr + 1'b1;
  end
endmodule

// メモリモジュール
module memory(addr, MCLK, data);
  parameter ADDR_WIDTH = `MEMORY_ADDRESS_WIDTH;
  parameter DATA_WIDTH = 8;
  input [ADDR_WIDTH-1:0] addr;
  input MCLK;
  output reg [DATA_WIDTH-1:0] data;

  reg [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];
  integer i;

  always @(posedge MCLK) begin
    data <= mem[addr];
  end

  // 初期化（サンプルプログラム）
  initial begin
    mem[8'h00] = 8'h10;
    mem[8'h01] = 8'h96;
    mem[8'h02] = 8'h14;
    mem[8'h03] = 8'h72;
    mem[8'h04] = 8'h21;
    mem[8'h05] = 8'h08;
    mem[8'h06] = 8'h31;
    for(i = 7; i < (1<<ADDR_WIDTH); i = i + 1) begin
      mem[i] = 8'h00;
    end
  end
endmodule

// トップモジュール
module week34processor(
  input MCLK,  // メモリクロック
  input PCLK,  // プロセッサクロック
  input Resetn,  // リセット（アクティブロー）
  input Run,  // 実行制御信号
  output [`MEMORY_ADDRESS_WIDTH-1:0] addr,  // メモリアドレス（デバッグ用）
  output [7:0] data,  // メモリデータ（デバッグ用）
  
  output Done,  // 実行完了信号
  output [7:0] A, G, R0, R1, R2, R3, Bus,  // レジスタとバス
  output [1:0] current_state,  // 現在の状態
  output [7:0] Enable,  // イネーブル信号
  output [6:0] IR_out  // 命令レジスタ
);

  wire [`MEMORY_ADDRESS_WIDTH-1:0] counter_addr;
  wire [7:0] memory_data;

  counter #(`MEMORY_ADDRESS_WIDTH) counter_inst(
    .MCLK(MCLK),
    .Resetn(Resetn),
    .addr(counter_addr)
  );

  memory #(`MEMORY_ADDRESS_WIDTH) memory_inst(
    .addr(counter_addr),
    .MCLK(MCLK),
    .data(memory_data)
  );

  processor processor_inst(
    .Clk(PCLK),
    .Resetn(Resetn),
    .Run(Run),
    .DIN(memory_data),
    .Done(Done),
    .A(A),
    .G(G),
    .R0(R0),
    .R1(R1),
    .R2(R2),
    .R3(R3),
    .Bus(Bus),
    .current_state(current_state),
    .Enable(Enable),
    .IR_out(IR_out)
  );

  // デバッグ出力の割り当て
  assign addr = counter_addr;
  assign data = memory_data;

endmodule