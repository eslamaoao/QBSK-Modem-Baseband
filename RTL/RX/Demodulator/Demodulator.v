module Demodulator 
 (
	input wire CLK,RST,
	input wire Demod_en,
	input wire [31:0] I,
	input wire [31:0] Q,
	
	output reg out_valid,
	output reg rdata
	
 );


reg [1:0] I_Q_compct ;
reg lut_valid;
/////////////// LUT ////////////////////

always@(posedge CLK or negedge RST)
	begin
	 if(!RST)
      begin
		I_Q_compct <= 2'd0;
		lut_valid  <= 1'b0;
	  end
	 else 
	  begin
		if(Demod_en)
		 begin 
			case({I[31],Q[31]})
			2'b10 : begin
						I_Q_compct <= 2'b00;
						lut_valid  <= 1'b1;
					end
			2'b00 : begin
						I_Q_compct <= 2'b01;
						lut_valid  <= 1'b1;
					end	
			2'b01 : begin
						I_Q_compct <= 2'b11;
						lut_valid  <= 1'b1;
					end
			2'b11 : begin
						I_Q_compct <= 2'b10;
						lut_valid  <= 1'b1;
					end
			endcase
	     end
	    else
		 begin
			I_Q_compct <= I_Q_compct;
			lut_valid  <= 1'b0;
		 end
	  end
	end

////////////////////////////////////////

reg flag ;
reg en_launch;
always @(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		flag <= 1'b0;
		en_launch <= 1'b0;
		out_valid <= 1'b0;
	 end
	 
	else
	 begin
		en_launch <= lut_valid ;
		if(en_launch || lut_valid)
		 begin
			if(!flag)
			 begin
				rdata <= I_Q_compct[1];
				flag  <= ~flag;
				out_valid <= 1'b1;
			 end
			else
			 begin
				rdata <= I_Q_compct[0];
				flag  <= ~flag;
				out_valid <= 1'b1;
			 end
		 end
		else
		 begin
			rdata <= rdata;
			flag  <= flag;
			out_valid <= 1'b0;
		 end
	 end
 end

endmodule