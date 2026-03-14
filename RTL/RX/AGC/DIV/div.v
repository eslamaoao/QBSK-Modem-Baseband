module div #(parameter D_SIZE = 9,parameter bit_shift = 2,parameter precision = D_SIZE+bit_shift  )
(
	input wire CLK,RST,
	input wire div_en,
	input wire fifo_en,
	input wire signed [D_SIZE-1:0] a,
	input wire signed [D_SIZE-1:0] b,
	
	
	output reg signed [3:0] out,
	output reg agc_valid
);

reg signed [precision-1:0] a_reg; 
reg signed [9:0] b_reg;




always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		b_reg   <= 'd0; 
	 end
	else
	 begin
	  if(div_en)
	   begin
		b_reg   <= b; 
	   end
	  else
	   begin
			b_reg   <= b_reg;  
	   end
	 end
		
 end
 
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		a_reg   <= 'd0;
	 end
	else
	 begin
	  if(fifo_en)
	   begin
		a_reg	<= a <<< bit_shift;
	   end
	  else
	   begin
			a_reg   <= 'd0;
	   end
	 end
		
 end
 
 
 reg agc_valid_reg;
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		out <= 'd0;
		agc_valid<=1'b0;
	 end
	else
	 begin
		 if(fifo_en)
	      begin
			out <= a_reg /b_reg;
			agc_valid <= 1'b1;
	      end
	     else
	      begin
			out <= 'd0;
			agc_valid<=1'b0;			
	      end
	 end
 end
 
/*
 always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		agc_valid <=1'b0;
	 end
	else
	 begin
		agc_valid <=agc_valid_reg;
	 end
 end*/
endmodule