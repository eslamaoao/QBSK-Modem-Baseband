module Phase_detector 
 ( 
	input wire CLK,RST,
	input wire strob_flag,
	input wire [31:0] I_filtered,
	input wire [31:0] Q_filtered,
	
	output reg [31:0] W
 );
 
 parameter [31:0] K1 = 32'hbc6703b0;
 parameter [31:0] K2 = 32'hb73dc8ac;
 parameter [31:0] N_1 = 32'h3e800000;
 
 reg [31:0] I_filtered_K,Q_filtered_K ;
 reg [31:0] I_filtered_K_1,Q_filtered_K_1 ;
 reg [31:0] I_filtered_K_2,Q_filtered_K_2 ;
 
 
 wire [31:0] I_filtered_sub_k2_k;
 wire [31:0] Q_filtered_sub_k2_k;
  
 wire [31:0] I_filtered_mul_k1_I_filtered_sub_k2_k;
 wire [31:0] Q_filtered_mul_k1_Q_filtered_sub_k2_k;
 
 wire [31:0] vp ;
 wire [31:0] v  ;
 wire [31:0] vi ;
 reg [31:0] vi_reg ;
 wire [31:0] err_mul_k2;
 wire  [31:0] W_wire;
 
 
 wire [31:0] phase_error_reg ;
 reg [31:0] error;

reg [1:0] counter = 2'd0;



 always@(posedge CLK or negedge RST )  // taking the W value
  begin
	if(!RST)
	 begin
		W <= 32'd0 ;
	 end
	 
	else
	  begin
		W <= W_wire;
	 end
  end 


 always@(posedge CLK or negedge RST )  // taking the vi value
  begin
	if(!RST)
	 begin
		vi_reg <= 32'd0 ;
	 end
	 
	else
	  begin
		vi_reg <= vi;
	 end
  end 


 always@(posedge CLK or negedge RST)  // counter to count the numb of strob_flag
  begin
	if(!RST)
	 begin
		counter <= 2'd0 ;
	 end
	else
	 begin
		if(strob_flag)
		  begin
			if(counter == 2'd2)
				counter <= 2'd0 ;
			else
				counter <= counter + 1'd1 ;
		  end 
		else
		 begin
			if(counter == 2'd2)
				counter <= 2'd0 ;
			else
				counter <= counter;
		 end
     end 
	 
  end

 reg debug;
 
 always@(posedge CLK or negedge RST )  // taking the error value 
  begin
	if(!RST)
	 begin
		error <= 32'd0 ;
		debug <= 1'b0;
	
	 end
	 
	else
	 begin
		if(counter==2'd2)
		 begin
			error <= phase_error_reg ;
			debug <= 1'b1;
		 end
		else
		 begin
			error <= 32'd0;
			debug <= 1'b0;
		
		 end
	 end
  end 




 
 always@(posedge CLK or negedge RST )  // y(k-2) registering the past two symbols
  begin
	if(!RST)
	 begin
		I_filtered_K <= 32'd0 ;
		Q_filtered_K <= 32'd0 ;
	 end
	 
	else
	 begin
		if(strob_flag)
		 begin
			I_filtered_K <= I_filtered ; 
			Q_filtered_K <= Q_filtered ;
		 end
		else
		 begin
			I_filtered_K <= I_filtered_K ; 
			Q_filtered_K <= Q_filtered_K ;
		 end
	 end
  end 
  
 always@(posedge CLK or negedge RST )  // y(k-1) registering the past one symbol
  begin
	if(!RST)
	 begin
		I_filtered_K_1 <= 32'd0 ;
		Q_filtered_K_1 <= 32'd0 ;
	 end
	 
	else
	 begin
		if(strob_flag)
		 begin
			I_filtered_K_1 <= I_filtered_K ;
			Q_filtered_K_1 <= Q_filtered_K ;
		 end
		else
		 begin
			I_filtered_K_1 <= I_filtered_K_1 ;
			Q_filtered_K_1 <= Q_filtered_K_1 ;
		 end
	 end
  end 
 
 always@(posedge CLK or negedge RST )  // y(k) registering the current symbol
  begin
	if(!RST)
	 begin
		I_filtered_K_2 <= 32'd0 ;
		Q_filtered_K_2 <= 32'd0 ;
	 end
	 
	else
	 begin
		if(strob_flag)
		 begin
			I_filtered_K_2 <= I_filtered_K_1 ;
			Q_filtered_K_2 <= Q_filtered_K_1 ;
		 end
		else
		 begin
			I_filtered_K_2 <= I_filtered_K_2 ;
			Q_filtered_K_2 <= Q_filtered_K_2 ;
		 end
	 end
  end
  
 Addition_sub I_filtered_sub_k2_k_ins // real ( y(k-2) - y(k)) 
	(
	 .a_operand  (I_filtered_K),
	 .b_operand  (I_filtered_K_2), 
	 .AddBar_Sub (1'b1),	
	 .result     (I_filtered_sub_k2_k) 
	);


 Addition_sub Q_filtered_sub_k2_k_ins //  imag ( y(k-2) - y(k)) 
	(
	 .a_operand  (Q_filtered_K),
	 .b_operand  (Q_filtered_K_2), 
	 .AddBar_Sub (1'b1),	
	 .result     (Q_filtered_sub_k2_k) 
	);
 
 Flt_MUL I_filtered_k1_mul_I_filtered_sub_k2_k_ins //  real(y(k-1)) * real(y(k-2)-y(k))
	(
	 .a_operand (I_filtered_K_1),
	 .b_operand (I_filtered_sub_k2_k),
	 .result (I_filtered_mul_k1_I_filtered_sub_k2_k)
	);

 Flt_MUL Q_filtered_k1_mul_Q_filtered_sub_k2_k_ins // imag(y(k-1)) * real(y(k-2)-y(k))
	(
	 .a_operand (Q_filtered_K_1),
	 .b_operand (Q_filtered_sub_k2_k),
	 .result (Q_filtered_mul_k1_Q_filtered_sub_k2_k)
	);

Addition_sub Phase_error    // real(y(k-1)) * real(y(k-2)-y(k)) + imag(y(k-1)) * real(y(k-2)-y(k))
	(
	 .a_operand  (I_filtered_mul_k1_I_filtered_sub_k2_k),
	 .b_operand  (Q_filtered_mul_k1_Q_filtered_sub_k2_k), 
	 .AddBar_Sub (1'b0),	
	 .result     (phase_error_reg) 
	);
	
	
	
///////////////////// W calculation Error //////////

Flt_MUL error_mul_k1 //   vp=error*k1
	(
	 .a_operand (error),
	 .b_operand (K1),
	 .result (vp)
	);	
	
Flt_MUL error_mul_k2 //  error*k2
	(
	 .a_operand (error),
	 .b_operand (K2),
	 .result (err_mul_k2)
	);	
	
Addition_sub vi_inst  // vi=vi+error*k2
	(
	 .a_operand  (vi_reg),
	 .b_operand  (err_mul_k2), 
	 .AddBar_Sub (1'b0),	
	 .result     (vi) 
	);
	
Addition_sub v_inst  // v=vi+vp 
	(
	 .a_operand  (vi),
	 .b_operand  (vp), 
	 .AddBar_Sub (1'b0),	
	 .result     (v) 
	);		
	
Addition_sub W_inst  //    w=1/N + v  ; where N = 4 so it's 0.25 + v , 0.25 = 3e800000 in hex as ieee 754 floating point single precision
	(
	 .a_operand  (v),
	 .b_operand  (32'h3e800000), 
	 .AddBar_Sub (1'b0),	
	 .result     (W_wire) 
	);		
	
endmodule 