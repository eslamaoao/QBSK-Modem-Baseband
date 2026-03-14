module interpolator 
 (
	input wire CLK,RST,
	input wire [31:0] I,
	input wire [31:0] Q,
	input wire [31:0] Mu,
	input wire strob_flag,
	input wire STR_EN,
	
	output reg [31:0] I_filtered,
	output reg [31:0] Q_filtered
 );
 
 reg [31:0] I_buffer [3:0] ;
 reg [31:0] Q_buffer [3:0] ;
 

 wire [31:0] Mu_2;
 wire [31:0] Mu_3;

 
 
 wire [31:0 ] hip_1_1 ;	// mu^3/6 
 wire [31:0 ] hip_1_2 ;	// -mu/6
 wire [31:0 ] hip1;
 
 wire [31:0 ] hip_2_1 ;	// -mu^3/2
 wire [31:0 ] hip_2_2 ;	// mu^2 /2 
 wire [31:0 ] hip2_s;
 wire [31:0 ] hip2;
  
 wire [31:0 ] hip_3_1 ; //  mu^3/2
 wire [31:0 ] hip_3_2 ; // -mu^2
 wire [31:0 ] hip_3_3 ; // -mu/2
 wire [31:0 ] hip3_s ;
 wire [31:0 ] hip3_s2 ;
 wire [31:0 ] hip3;
 
 wire [31:0 ] hip_4_1 ; // -mu^3/6
 wire [31:0 ] hip_4_2 ; //  mu^2/2
 wire [31:0 ] hip_4_3 ; // -mu/3
 wire [31:0 ] hip4_s; 
 wire [31:0 ] hip4; 
 
 
 wire [31:0] xip_I_1;
 wire [31:0] xip_I_2; 
 wire [31:0] xip_I_3; 
 wire [31:0] xip_I_4;
 
 wire [31:0] xip_I_s1;
 wire [31:0] xip_I_s2;
 wire [31:0] xip_I;
 
 wire [31:0] xip_Q_1;
 wire [31:0] xip_Q_2; 
 wire [31:0] xip_Q_3; 
 wire [31:0] xip_Q_4;
 
 wire [31:0] xip_Q_s1;
 wire [31:0] xip_Q_s2;
 wire [31:0] xip_Q; 
 
 always@(posedge CLK or negedge RST )
  begin
	if (!RST)
	 begin
		I_buffer[0] <= 32'd0 ;
		I_buffer[1] <= 32'd0 ;
		I_buffer[2] <= 32'd0 ;
		I_buffer[3] <= 32'd0 ;
	 end
	else
	 begin
		if(STR_EN)
		 begin
			I_buffer[0] <= I ;
			I_buffer[1] <= I_buffer[0] ;
			I_buffer[2] <= I_buffer[1] ;
			I_buffer[3] <= I_buffer[2] ;
		 end
		else
		 begin
			I_buffer[0] <= I_buffer[0] ;
			I_buffer[1] <= I_buffer[1] ;
			I_buffer[2] <= I_buffer[2] ;
			I_buffer[3] <= I_buffer[3] ;
		 end
	 end
  end
 
 always@(posedge CLK or negedge RST )
  begin
	if (!RST)
	 begin
		Q_buffer[0] <= 32'd0 ;
		Q_buffer[1] <= 32'd0 ;
		Q_buffer[2] <= 32'd0 ;
		Q_buffer[3] <= 32'd0 ;
	 end
	else
	 begin
		if(STR_EN)
		 begin
			Q_buffer[0] <= Q ;
			Q_buffer[1] <= Q_buffer[0] ;
			Q_buffer[2] <= Q_buffer[1] ;
			Q_buffer[3] <= Q_buffer[2] ;
		 end
		else
		 begin
			Q_buffer[0] <= Q_buffer[0] ;
			Q_buffer[1] <= Q_buffer[1] ;
			Q_buffer[2] <= Q_buffer[2] ;
			Q_buffer[3] <= Q_buffer[3] ;
		 end
		
	 end
  end
  
  
  	
	
 Flt_MUL Mu_sq
	(
	 .a_operand (Mu),
	 .b_operand (Mu),
	 .result (Mu_2)
	);
	
 Flt_MUL Mu_third
	(
	 .a_operand (Mu_2),
	 .b_operand (Mu),
	 .result (Mu_3)
	);


/////////////////////////////////////////////////
//////////////// hip1 /////////////////////////
/////////////////////////////////////////////
 Flt_MUL hip_1_1_ins  // mu^3/6 >>> mu^3 * (1/6) 
	(
	 .a_operand (Mu_3),
	 .b_operand (32'h3e2aaaab),
	 .result (hip_1_1)
	);
		
 Flt_MUL hip_1_2_ins  // -mu/6
	(
	 .a_operand (Mu),
	 .b_operand (32'hbe2aaaab),
	 .result (hip_1_2)
	);

 Addition_sub hip1_ins
	(
	 .a_operand  (hip_1_2), //  -mu/6
	 .b_operand  (hip_1_1),// mu^3/6
	 .AddBar_Sub (1'b0),	
	 .result     (hip1) // mu^3/6-mu/6
	);

/////////////////////////////////////////////////////
////////////////////////////////////////////////////
///////////////////////////////////////////////////



/////////////////////////////////////////////////
//////////////// hip2 /////////////////////////
/////////////////////////////////////////////

 Flt_MUL hip_2_1_ins  // -mu^3/2 >>> ( mu^3 * (-1/2) )
	(
	 .a_operand (Mu_3),
	 .b_operand (32'hbf000000),
	 .result (hip_2_1) // -mu^3/2
	);
		
 Flt_MUL hip_2_2_ins  //  mu^2 /2 
	(
	 .a_operand (Mu_2),
	 .b_operand (32'h3f000000),
	 .result (hip_2_2) // mu^2 /2 
	);

 Addition_sub hip2_s_ins
	(
	 .a_operand  (Mu), // mu
	 .b_operand  (hip_2_1),// -mu^3/2
	 .AddBar_Sub (1'b0),	
	 .result     (hip2_s) // mu^3/6-mu/6
	);
	
 Addition_sub hip2_ins
	(
	 .a_operand  (hip2_s), // mu^3/6-mu/6
	 .b_operand  (hip_2_2),// mu^2 /2 
	 .AddBar_Sub (1'b0),	
	 .result     (hip2) //  -mu^3/2 + mu^2/2 + mu
	);
/////////////////////////////////////////////////////
////////////////////////////////////////////////////
///////////////////////////////////////////////////



/////////////////////////////////////////////////
//////////////// hip3 /////////////////////////
/////////////////////////////////////////////

assign hip_3_1 = {~hip_2_1[31],hip_2_1[30:0]} ; // mu^3/2


assign hip_3_2 = {~Mu_2[31],Mu_2[30:0]} ; //  -mu^2

 Flt_MUL hip_3_3_ins  //  - mu/2
	(
	 .a_operand (Mu),
	 .b_operand (32'hbf000000),
	 .result (hip_3_3) // - mu/2 
	);
	
Addition_sub hip_3_s1_ins
	(
	 .a_operand  (hip_3_1), // mu^3/2
	 .b_operand  (hip_3_2),// -mu^2
	 .AddBar_Sub (1'b0),	
	 .result     (hip3_s2) // mu^3/2 - mu^2
	);
 Addition_sub hip_3_4_ins
	(
	 .a_operand  (hip_3_3), // - mu/2 
	 .b_operand  (32'h3f800000),// 1
	 .AddBar_Sub (1'b0),	
	 .result     (hip3_s) // 1- mu/2 
	);

 Addition_sub hip_3_ins
	(
	 .a_operand  (hip3_s), // 1- mu/2 
	 .b_operand  (hip3_s2),// mu^3/2 - mu^2
	 .AddBar_Sub (1'b0),	
	 .result     (hip3) // 1- mu/2  + mu^3/2 - mu^2
	);

/////////////////////////////////////////////////////
////////////////////////////////////////////////////
///////////////////////////////////////////////////



/////////////////////////////////////////////////
//////////////// hip4 /////////////////////////
/////////////////////////////////////////////

assign hip_4_1 = {~hip_1_1[31],hip_1_1[30:0]} ; // -mu^3/6

assign hip_4_2 = hip_2_2 ; // mu^2/2


 Addition_sub hip4_s_ins
	(
	 .a_operand  (hip_4_1), //  -mu^3/6
	 .b_operand  (hip_4_2),// mu^2/2
	 .AddBar_Sub (1'b0),	
	 .result     (hip4_s) // mu^2/2 -mu^3/6
	);

 Flt_MUL hip_4_3_ins  //  - mu/3
	(
	 .a_operand (Mu),
	 .b_operand (32'hbeaaaaab), // -1/3
	 .result (hip_4_3) // - mu/3
	);


 Addition_sub hip4_ins
	(
	 .a_operand  (hip_4_3), //  - mu/3
	 .b_operand  (hip4_s),// mu^2/2 -mu^3/6
	 .AddBar_Sub (1'b0),	
	 .result     (hip4) // mu^2/2 - mu^3/6 - mu/3
	);






/////////////////////////////////////////////////////
////////////////////////////////////////////////////
///////////////////////////////////////////////////	







/////////////////////////////////////////////////
//////////////// xip_I /////////////////////////
/////////////////////////////////////////////

 Flt_MUL xip_I1_ins  
	(
	 .a_operand (hip1),
	 .b_operand (I_buffer[0]),
	 .result (xip_I_1) 
	);
		

 Flt_MUL xip_I2_ins  
	(
	 .a_operand (hip2),
	 .b_operand (I_buffer[1]),
	 .result (xip_I_2)  
	);
		

 Flt_MUL xip_I3_ins  
	(
	 .a_operand (hip3),
	 .b_operand (I_buffer[2]),
	 .result (xip_I_3)  
	);
		
 Flt_MUL xip_I4_ins  
	(
	 .a_operand (hip4),
	 .b_operand (I_buffer[3]),
	 .result (xip_I_4) 
	);
		
///// adding all the xip_I together ////////



 Addition_sub xip_I1_s1_ins
	(
	 .a_operand  (xip_I_1), 
	 .b_operand  (xip_I_2),
	 .AddBar_Sub (1'b0),	
	 .result     (xip_I_s1) 
	);

Addition_sub xip_I1_s2_ins
	(
	 .a_operand  (xip_I_3), 
	 .b_operand  (xip_I_4),
	 .AddBar_Sub (1'b0),	
	 .result     (xip_I_s2) 
	);

Addition_sub xip_I1_2_ins
	(
	 .a_operand  (xip_I_s1), 
	 .b_operand  (xip_I_s2),
	 .AddBar_Sub (1'b0),	
	 .result     (xip_I) 
	);

/////////////////////////////////////////////////////
////////////////////////////////////////////////////
///////////////////////////////////////////////////	


/////////////////////////////////////////////////
//////////////// xip_Q /////////////////////////
/////////////////////////////////////////////

 Flt_MUL xip_Q1_ins  
	(
	 .a_operand (hip1),
	 .b_operand (Q_buffer[0]),
	 .result (xip_Q_1) 
	);
		

 Flt_MUL xip_Q2_ins  
	(
	 .a_operand (hip2),
	 .b_operand (Q_buffer[1]),
	 .result (xip_Q_2)  
	);
		

 Flt_MUL xip_Q3_ins  
	(
	 .a_operand (hip3),
	 .b_operand (Q_buffer[2]),
	 .result (xip_Q_3)  
	);
		
 Flt_MUL xip_Q4_ins  
	(
	 .a_operand (hip4),
	 .b_operand (Q_buffer[3]),
	 .result (xip_Q_4) 
	);
		
///// adding all the xip_Q together ////////



 Addition_sub xip_Q1_s1_ins
	(
	 .a_operand  (xip_Q_1), 
	 .b_operand  (xip_Q_2),
	 .AddBar_Sub (1'b0),	
	 .result     (xip_Q_s1) 
	);

Addition_sub xip_Q1_s2_ins
	(
	 .a_operand  (xip_Q_3), 
	 .b_operand  (xip_Q_4),
	 .AddBar_Sub (1'b0),	
	 .result     (xip_Q_s2) 
	);

Addition_sub xip_Q1_2_ins
	(
	 .a_operand  (xip_Q_s1), 
	 .b_operand  (xip_Q_s2),
	 .AddBar_Sub (1'b0),	
	 .result     (xip_Q) 
	);

/////////////////////////////////////////////////////
////////////////////////////////////////////////////
///////////////////////////////////////////////////	






/////////////////////////////////////////////////
//////////////// launch_output /////////////////////////
/////////////////////////////////////////////


always@(posedge CLK or negedge RST )
 begin
	if(!RST)
	 begin
		I_filtered <= 32'd0;
		Q_filtered <= 32'd0;
	 end
	else
	 begin
		if(STR_EN)
		 begin
			if(strob_flag)
			 begin
				I_filtered <= xip_I ;
				Q_filtered <= xip_Q ;
			 end
			else
			 begin
				I_filtered <= I_filtered ;
				Q_filtered <= Q_filtered ;
			 end
		 end
		 
		else
		 begin
			I_filtered <= 32'd0;
			Q_filtered <= 32'd0;
		 end
	end
		
 end


 
endmodule 