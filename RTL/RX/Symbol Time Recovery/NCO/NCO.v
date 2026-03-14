module NCO
 (
	input wire CLK , RST,
	input wire [31:0] W,
	input wire STR_EN,
	
	output reg strob_flag,
	output reg [31:0]Mu
 );
 
 reg  [31:0] count 		;
 wire [31:0] cnt_result ;   
 wire [31:0] mu_wire ;
 wire [31:0] cnt_plus_one  ;
 wire [31:0] mu_plus_one  ;
 reg  [31:0] strob_count;
 Addition_sub count_sub_W
	(
	 .a_operand  (count),
	 .b_operand  (W), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b1),	//If Add_Sub is low then Addition else Subtraction.
	 .result     (cnt_result) //Outputs in the format of IEEE-754 Representation.
	);
	
 Addition_sub count_add_one
	(
	 .a_operand  (cnt_result),
	 .b_operand  (32'h3f800000), // 1
	 .AddBar_Sub (1'b0),	//If Add_Sub is low then Addition else Subtraction.
	 .result     (cnt_plus_one) //Outputs in the format of IEEE-754 Representation.
	);
	    
 Division  counter_div_w
		(
		  .a_operand (cnt_result),
		  .b_operand (W),
		  .result    (mu_wire)
		);
		
 Addition_sub mu_add_one
	(
	 .a_operand  (mu_wire),
	 .b_operand  (32'h3f800000), // 1
	 .AddBar_Sub (1'b0),	//If Add_Sub is low then Addition else Subtraction.
	 .result     (mu_plus_one) //Outputs in the format of IEEE-754 Representation.
	);	
		
	//assign 	strob_flag = cnt_result[31] ? 1 : 0;
	
 always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		strob_flag <= 1'b0;
		Mu         <= 32'd0;
		count    <= 32'h3f800000;
		strob_count <= 1'd0;
	 end
	else
	 begin
		if(STR_EN)
		 begin
			if(cnt_result[31])
			 begin
				strob_flag <= 1'b1 ;
				count <= cnt_plus_one ;
				strob_count <= strob_count + 1'd1;
				if(cnt_result[30:0] == W[30:0])
					Mu <=32'd0;
				else
					Mu <= mu_plus_one ;
			 end
			else
			 begin
				count <= cnt_result ;
				strob_flag <= 1'b0 ;
				Mu <= Mu ;
				strob_count <= strob_count;
			 end 
		 end
		
		else
		 begin
			strob_flag  <= 1'b0;
			Mu          <= 32'd0;
			count       <= 32'h3f800000;
			strob_count <= 1'd0;
		 end
	end
		
  end

endmodule 
