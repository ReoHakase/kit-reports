module week1counter(Clk, Load, Set_Value, Count_Out);
	input Clk;
	input Load;
	input [7:0] Set_Value;
	output reg [7:0] Count_Out;
	
	always @(posedge Clk)
		if(Load)
			Count_Out <= Set_Value;
		else
			Count_Out <= Count_Out + 1'b1;
endmodule