module week1fsm(CLK, I, RSTN, O, S);
	input CLK, I, RSTN;
	output O;
	output [2:0] S;
	parameter S0 = 3'b000,
	          S1 = 3'b001,
				 S2 = 3'b010,
				 S3 = 3'b011,
				 S4 = 3'b100;
	reg [2:0] current_state, next_state;
	assign O = (current_state == S4) ? 1'b1 : 1'b0;
	assign S = current_state;
	always @(posedge CLK)
		if(!RSTN)
			current_state <= S0;
		else
			current_state <= next_state;
	always @(current_state or I)
		case(current_state)
			S0: next_state = (I) ? S1 : S0;
			S1: next_state = (I) ? S1 : S2;
			S2: next_state = (I) ? S3 : S0;
			S3: next_state = (I) ? S1 : S4;
			S4: next_state = (I) ? S3 : S0;
			// default: next_state = 3'bxxx;
			default: next_state = S0;
		endcase
endmodule
