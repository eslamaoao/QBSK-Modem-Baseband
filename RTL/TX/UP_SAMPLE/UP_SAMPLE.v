module Up_sample
 (
	input wire CLK,RST,
	input wire up_sample_en,
	input wire signed [1:0] symbol,
	output reg signed [1:0] up_sample_out
 );
 
 always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		up_sample_out <= 2'd0;
	 end
	else
	 begin
		if (up_sample_en)
		 begin
			up_sample_out <= symbol ;
		 end
		else
		 begin
			up_sample_out <= 2'd0 ;
		 end
	 end
  end
endmodule