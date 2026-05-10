//module d_ff(Clk, D, Q);
//	input Clk, D;
//	output Q;
//	reg Q;
//	always @(posedge Clk)
//		Q <= D;
//endmodule

module d_latch(EN, D, Q);
	input EN, D;
	output Q;
	reg Q;
	always @(EN or D)
		if(EN)
			Q <= D;
endmodule

module week1dff(Clk, D, Q);
	input Clk, D;
	output Q;
	wire Qmaser;
	d_latch master(~Clk, D, Qmaster);
	d_latch slave(Clk, Qmaster, Q);
endmodule

