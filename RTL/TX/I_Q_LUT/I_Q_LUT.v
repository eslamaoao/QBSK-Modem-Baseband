module I_Q_LUT 
 (
	input wire CLK,RST,
	input wire capture_en,
	input wire lunch_en,
	input wire DATA_IN,
	
	output  reg signed [1:0] I, // {sign,bit} the extra bit for the sign +ve or -ve
	output  reg signed [1:0] Q // {sign,bit} the extra bit for the sign +ve or -ve
 ); 
 
 reg [1:0] i_q_temp;
 reg flag ;
 
 
 always@(posedge CLK or negedge RST)
  begin
	if(!RST)
	 begin
		i_q_temp <= 2'd0 ;
		flag <= 1'b0;
 	 end
	else
	 begin
		if(capture_en)
		 begin
			if(!flag)
			 begin
				i_q_temp[0] <= DATA_IN;
				flag <= 1'b1 ;
			 end
			else
			 begin
				i_q_temp[1] <= DATA_IN;
				flag <= 1'b0 ;
			 end
		 end
		else
		 begin
			i_q_temp <= i_q_temp;
		 end
	 end
  end
  
  always@(posedge CLK or negedge RST)
	begin
	 if(!RST)
      begin
		I <= 2'd0 ;
		Q <= 2'd0 ;
	  end
	 else
	  begin
		if(lunch_en)
		 begin  
			case(i_q_temp) //This mapping maintains the Gray coding property, where adjacent constellation points differ by only one bit.
			
			2'b10 : begin
						I <=  2'd1;
						Q <=  2'd1 ;
					end
			2'b00 : begin
						I <=  -2'd1 ;
						Q <=  2'd1 ;
					end	
			2'b01 : begin
						I <= -2'd1 ;
						Q <= -2'd1 ;
					end
			2'b11 : begin
						I <= 2'd1;
						Q <= -2'd1;
					end
			endcase
	     end
	    else
		 begin
			I <= I ;
			Q <= Q ;
		 end
	  end
	end
  
  
  
endmodule
