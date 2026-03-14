module Error_calc #( parameter Nswitch = 4999)
 (
	input wire [31:0] real_y1,real_y2,real_y3,
	input wire [31:0] imag_y1,imag_y2,imag_y3,
	
	input wire CLK,
	input wire RST,
	input wire Error_calc_en,
	
	output reg Error_calc_valid,
	output reg [31:0] real_error1,imag_error1,
	output reg [31:0] real_error2,imag_error2
 );
 

 wire [31:0] real_y1_squared;
 

 wire [31:0] imag_y1_squared;
 
 
 wire [31:0] error_sub_1;
 wire [31:0] error_sub_2;
 
 wire [31:0] real_error1_sub_3;
 wire [31:0] imag_error1_sub_3;
 
 wire [31:0] real_error2_sub_3;
 wire [31:0] imag_error2_sub_3;
 
 wire [31:0] real_error1_final;
 wire [31:0] imag_error1_final;
 


 Flt_MUL real_y1_square //real(y1)^2 
    (
	 .a_operand (real_y1),
	 .b_operand (real_y1),
	 .result (real_y1_squared)
	);

 Flt_MUL imag_y1_square // imag(y1)^2
    (
	 .a_operand (imag_y1),
	 .b_operand (imag_y1),
	 .result (imag_y1_squared)
	);
 
 Addition_sub  error1_sub_1             // real(y1)^2 + imag(y1)^2
	(
	 .a_operand (imag_y1_squared),
	 .b_operand (real_y1_squared), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b0),	//If Add_Sub is low then Addition else Subtraction.
	 .result (error_sub_1) //Outputs in the format of IEEE-754 Representation.
	);
 
 
 
 Addition_sub  error1_sub_2            // 2 - ( (real(y1)^2 + imag(y1)^2) )
	(
	 .a_operand (32'h40000000),
	 .b_operand (error_sub_1), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b1),	//If Add_Sub is low then Addition else Subtraction.
	 .result (error_sub_2) //Outputs in the format of IEEE-754 Representation.
	);
 

 Flt_MUL real_error1_final_ins  // real(y1)*(2 - ( (real(y1)^2 + imag(y1)^2) ))
    (
	 .a_operand (real_y1),
	 .b_operand (error_sub_2),
	 .result (real_error1_final)
	);
	
	
 Flt_MUL imag_error1_final_ins // imag(y1)*(2 - ( (real(y1)^2 + imag(y1)^2) ))
    (
	 .a_operand (imag_y1),
	 .b_operand (error_sub_2),
	 .result (imag_error1_final)
	);
 
 
 
 
 ////////////////////////////////////////////////////////////////////////////////
 ///////////////////////////////////////////////////////////////////////////////
 
  Addition_sub  real_error1_sub_3_ins           // real(y3) - real(y1) 
	(
	 .a_operand (real_y3),
	 .b_operand (real_y1), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b1),	//If Add_Sub is low then Addition else Subtraction.
	 .result (real_error1_sub_3) //Outputs in the format of IEEE-754 Representation.
	);
 
  Addition_sub  imag_error1_sub_3_ins           //  imag(y3) -  imag(y1) 
	(
	 .a_operand (imag_y3),
	 .b_operand (imag_y1), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b1),	//If Add_Sub is low then Addition else Subtraction.
	 .result (imag_error1_sub_3) //Outputs in the format of IEEE-754 Representation.
	); 
 
 
 ////////////////////////////////////////////////////////////////////////////////
 ///////////////////////////////////////////////////////////////////////////////
 
 
   Addition_sub  real_error2_sub_3_ins           //  error2(n)= error1(n)+ y2
	(
	 .a_operand (real_y2),
	 .b_operand (real_error1_sub_3), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b0),	//If Add_Sub is low then Addition else Subtraction.
	 .result (real_error2_sub_3) //Outputs in the format of IEEE-754 Representation.
	);
 
  Addition_sub  imag_error2_sub_3_ins           //  imag(y3) -  imag(y1) 
	(
	 .a_operand (imag_y2),
	 .b_operand (imag_error1_sub_3), //Inputs in the format of IEEE-754 Representation.
	 .AddBar_Sub (1'b0),	//If Add_Sub is low then Addition else Subtraction.
	 .result (imag_error2_sub_3) //Outputs in the format of IEEE-754 Representation.
	); 
 
 
 

reg [12:0] flag;
reg n ;
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		n <= 1'b0;
		flag <= 1'b0;
	 end
	 
	else if (flag < Nswitch )
	 begin
		flag <= flag + 1'b1;
		n <= 1'b1;
	 end
	else 
	 begin
		flag <= flag;
		n <= 1'b0;
	 end
		
 end
 reg Error_calc_en_reg;
 ///////////////// reg input en /////////////
 always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		Error_calc_en_reg <= 1'b0;
	 end
	else 
	 begin
		Error_calc_en_reg <= Error_calc_en;
	 end
	
 end
 /////////////////////
always@(*)
 begin
	if (Error_calc_en)
	 begin
		if(n)
		 begin
			real_error1 = real_error1_final;
			imag_error1 = imag_error1_final;
			real_error2 = 32'h0;
			imag_error2 = 32'h0;
			Error_calc_valid = 1'b1;
		 end
		else
		 begin
			real_error1 = real_error1_sub_3;
			imag_error1 = imag_error1_sub_3;
			real_error2 = real_error2_sub_3;
			imag_error2 = imag_error2_sub_3;
			Error_calc_valid = 1'b1;
		 end
	 
	 end
	 
	else
	 begin
		real_error1 = 32'h0;
		real_error2 = 32'h0;
		
		imag_error1 = 32'h0;
		imag_error2 = 32'h0;
		Error_calc_valid = 1'b0;
	 end
  end
  
 /*
 always@(posedge CLK or negedge RST)
  begin
	if(!RST)
	 begin
		real_error1 <= 32'h0;
		real_error2 <= 32'h0;
		
		imag_error1 <= 32'h0;
		imag_error2 <= 32'h0;
		Error_calc_valid <= 1'b0;
		n <= 13'd0;
	 end
	
	else if (Error_calc_en)
	 begin
		Error_calc_valid <= 1'b1;
		if(n)
		 begin
			real_error1 <= real_error1_final;
			imag_error1 <= imag_error1_final;
			
			real_error2 <= 32'h0;
			imag_error2 <= 32'h0;
		
		 end
		
		else
		 begin
			real_error1 <= real_error1_sub_3;
			imag_error1 <= imag_error1_sub_3;
			
			real_error2 <= real_error2_sub_3;
			imag_error2 <= imag_error2_sub_3;
			
		 end
	 
	 end
	 
	else
	 begin
		real_error1 <= 32'h0;
		real_error2 <= 32'h0;
		
		imag_error1 <= 32'h0;
		imag_error2 <= 32'h0;

		
		Error_calc_valid <= 1'b0;
	 end
  end
  
 */
  
  
endmodule 