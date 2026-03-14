module Edge_counter
	(
		input wire CLK,RST,
		input wire edge_cnt_en,
		
		
		output wire [3:0]edge_cnt,
		output wire lunch_en
	);
	
	
	reg [3:0]  edge_counter ;
	reg 	   bit_counter  ;
	
	assign edge_cnt = edge_counter ;
	assign edge_max = (edge_counter == 4'd7);
	assign bit_max = (bit_counter ==  1'd1);
	assign lunch_en = bit_counter ;
	always@(posedge CLK or negedge RST )
	 begin
		if(!RST)
		 begin
			edge_counter <= 0;
			bit_counter  <= 0;
		 end
		else
		 begin
			if(edge_cnt_en)
			 begin
				if(!edge_max)
				 begin
					edge_counter <= edge_counter + 1'd1;
					bit_counter <= 1'd0 ;
				 end
				else
				 begin
					edge_counter <= 4'd0 ;
					if(!bit_max)
					 begin
						bit_counter <= bit_counter + 1'd1;
					 end
					else
					 begin
						bit_counter <= 1'd0 ;
					 end
				 end
			 end
		 end
		 
	 end
	 
endmodule