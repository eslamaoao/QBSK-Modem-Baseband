module CR_PLL 
 (
	input wire CLK,RST,
	input wire En_CR_PLL,
	input wire [31:0]I_rx_symbols0,
	input wire [31:0]Q_rx_symbols0,
	
	output reg CR_PLL_VALID,
	output reg [31:0]I_rx_symbols1,
	output reg [31:0]Q_rx_symbols1
 );
 
 parameter KI = 32'hbca493c9;
 parameter KP = 32'hbe7ced91;
 reg [31:0] I_slicer,Q_slicer ;
 reg [31:0] I_rx_symbols0_reg [1:0];
 reg [31:0] Q_rx_symbols0_reg [1:0];
 
 
 reg [31:0] error_reg;
 
 wire [31:0] error_sub1,error_sub2,error;
 
 wire [31:0] correction_wire ; 
 
 wire [31:0] KI_mul_error,KP_mul_error,integral_PID_out_wire;
 reg [31:0] integral_PID_out_reg,KP_mul_error_reg,correction_reg;
 wire [31:0] seta_wire,seta_wire2,seta_condition;
 reg [31:0] seta_reg,seta_reg2,seta_final_reg;
 
 wire [31:0] LOC_wire,loc_Q_seta_less_one;
 
 wire [31:0] I_out,Q_out ;
 reg [31:0] LOC_reg,loc_Q;
 
wire [31:0] I_rx_symbols0_gained;
wire [31:0] Q_rx_symbols0_gained; 
reg flag ;
 // rx_symbols=rx_symbols*1.25;Gain must be adjusted to align the constellation to that of the used MQAM	
 //QPSK gain=1.25, 16-QAM=2.74							 
 //phase detector gain = var(constellation points) 
 //phase detector gain = 1 for QPSK and 10 for 16-QAM
											 
  Flt_MUL rx_symol_mul_gain_I
	(
	 .a_operand (I_rx_symbols0),
	 .b_operand (32'h 3fa00000), // 1.25
	 .result (I_rx_symbols0_gained)
	);
	
	Flt_MUL rx_symol_mul_gain_Q	 									 
	(											 
	 .a_operand (Q_rx_symbols0),
	 .b_operand (32'h 3fa00000),
	 .result (Q_rx_symbols0_gained)
	);
 always@(posedge CLK or negedge RST ) // register the input 
  begin
	if(!RST)
	 begin
		I_rx_symbols0_reg[0] <= 32'd0;
		Q_rx_symbols0_reg[0] <= 32'd0;
		
		I_rx_symbols0_reg[1] <= 32'd0;
		Q_rx_symbols0_reg[1] <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
		 begin
			I_rx_symbols0_reg[0] <= I_rx_symbols0_gained;
			Q_rx_symbols0_reg[0] <= Q_rx_symbols0_gained;
			
			
			I_rx_symbols0_reg[1] <= I_rx_symbols0_reg[0];
			Q_rx_symbols0_reg[1] <= Q_rx_symbols0_reg[0];
		 end
		else
		 begin
			I_rx_symbols0_reg[0]  <= I_rx_symbols0_reg[0];
			Q_rx_symbols0_reg[0]  <= Q_rx_symbols0_reg[0];
			
			I_rx_symbols0_reg[1]  <= I_rx_symbols0_reg[1];
			Q_rx_symbols0_reg[1]  <= Q_rx_symbols0_reg[1];
		 end
	 end
  
  end
  
 always@(posedge CLK or negedge RST ) // slicer
  begin
	if(!RST)
	 begin
		I_slicer <= 32'd0;
		Q_slicer <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
		 begin
			if(I_rx_symbols0_reg[1][31])
				I_slicer <= 32'hbf800000;
			else
				I_slicer <= 32'h3f800000;
				
			if(Q_rx_symbols0_reg[1][31])
				Q_slicer <= 32'hbf800000;
			else
				Q_slicer <= 32'h3f800000;
		 end
		 
		else
		 begin
			I_slicer <= I_slicer;
			Q_slicer <= Q_slicer;
		 end
	 end
  
  end
  
 
  // calculating the error  error=real(x)*imag(y)-imag(x)*real(y) 
  //  error = (I_slicer * Q_rx_symbols0_reg) - (Q_slicer * I_rx_symbols0_reg_n_1)
  
  
 Flt_MUL error_sub1_ins 		// 	(I_slicer * Q_rx_symbols0_reg)			
	(											 
	 .a_operand (I_slicer),
	 .b_operand (Q_rx_symbols0_reg[1]),
	 .result (error_sub1)
	);
	
 Flt_MUL error_sub2_ins 		// 	(Q_slicer * I_rx_symbols0_reg_n_1)
	(											 
	 .a_operand (Q_slicer),
	 .b_operand (I_rx_symbols0_reg[1]),
	 .result (error_sub2)
	);

Addition_sub error_ins    
	(
	 .a_operand  (error_sub1),
	 .b_operand  (error_sub2), 
	 .AddBar_Sub (1'b1),	
	 .result     (error) 
	);
	
	
 always@(posedge CLK or negedge RST ) // reg the errror 
  begin								 
	if(!RST)
	 begin
		error_reg <= 32'd0;
	 end
	
	else
	 begin
		error_reg <= error;
	 end
  
  end  
  
  
    /* ------------------------------------
	|	calculating the correctoin value  |
    | 	I=I+Ki*error;					  |
    | 	P=Kp*error;						  |
    |	correction=I+P;					  |
	|-------------------------------------*/
  
 Flt_MUL U0_integral_PID_ins 		// 	Ki*error
	(											 
	 .a_operand (KI),
	 .b_operand (error),
	 .result (KI_mul_error)
	);
	
    	
 Addition_sub U1_integral_PID_ins    // I=I+Ki*error;
	(
	 .a_operand  (KI_mul_error),
	 .b_operand  (integral_PID_out_reg), 
	 .AddBar_Sub (1'b0),	
	 .result     (integral_PID_out_wire) 
	);
 
  

always@(posedge CLK or negedge RST ) // reg the I=I+Ki*error;
  begin								 
	if(!RST)
	 begin
		integral_PID_out_reg <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
			integral_PID_out_reg <= integral_PID_out_wire;
		else
			integral_PID_out_reg <= integral_PID_out_reg;
		
	 end
  
  end 
  
  Flt_MUL U0_P_PID_ins 		// 	P=Kp*error;	
	(											 
	 .a_operand (KP),
	 .b_operand (error),
	 .result (KP_mul_error)
	);
	
always@(posedge CLK or negedge RST ) // reg the P=Kp*error;
  begin								 
	if(!RST)
	 begin
		KP_mul_error_reg <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
			KP_mul_error_reg <= KP_mul_error;
		else
			KP_mul_error_reg <= KP_mul_error_reg;
	 end
  
  end 	
  
 Addition_sub correction_ins    // correction=I+P
	(
	 .a_operand  (integral_PID_out_reg),
	 .b_operand  (KP_mul_error_reg), 
	 .AddBar_Sub (1'b0),	
	 .result     (correction_wire) 
	);
	
 always@(posedge CLK or negedge RST ) // reg the correction
  begin								 
	if(!RST)
	 begin
		correction_reg <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
			correction_reg <= correction_wire;
		else	
			correction_reg <= correction_reg;
	 end
  
  end 
  
 Addition_sub U0_seta_ins    // calculating seta
	(
	 .a_operand  (seta_final_reg),
	 .b_operand  (correction_reg), 
	 .AddBar_Sub (1'b0),	
	 .result     (seta_wire) 
	);
	
 always@(posedge CLK or negedge RST ) // reg seta 
  begin								 
	if(!RST)
	 begin
		seta_reg <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
			seta_reg <= seta_wire ;
		else
			seta_reg <=  32'd0 ;	
	 end
  
  end 
  
 Addition_sub U1_seta_ins    // calculating  seta = seta - 2*pi
	(
	 .a_operand  (seta_reg),
	 .b_operand  (32'hc0c90fdb), // -2*pi
	 .AddBar_Sub (1'b0),	
	 .result     (seta_wire2) 
	);
	
	
always@(posedge CLK or negedge RST ) // reg seta_reg2 
  begin								 
	if(!RST)
	 begin
		seta_reg2 <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
		 begin
			seta_reg2 <= seta_wire2 ;
		 end
		else
			seta_reg2 <= 32'd0 ;
	 end
  
  end  
  
 
 always@(posedge CLK or negedge RST ) // reg seta_final 
  begin								 
	if(!RST)
	 begin
		seta_final_reg <= 32'd0;
	 end
	
	else
	 begin
		if(En_CR_PLL)
		 begin
			if(seta_reg2[31])
				seta_final_reg <= seta_reg ;
			else
				seta_final_reg <= seta_reg2 ;
		 end
		 
		else
			seta_final_reg <= seta_final_reg ;
		
	 end
  
  end
 
 ///////////////////////////////////////
 /////////// LOC calc /////////////////
 /////////////////////////////////////
 
 // first we need to calc seta -1 to mimic seta <1 if the value is negative that's means seta is actually < 1 if positive then seta > 1
 
  Addition_sub U0_LOC    // calculating  seta = seta - 1
	(
	 .a_operand  (seta_final_reg),
	 .b_operand  (32'hbf800000), 
	 .AddBar_Sub (1'b0),	
	 .result     (seta_condition) 
	);
	
	
 Addition_sub U1_LOC    // calculating   loc_img = (seta - 2*pi);  if seta < 1
   ( .a_operand  (seta_final_reg),
	 .b_operand  (32'hc0c90fdb), 
	 .AddBar_Sub (1'b0),	
	 .result     (loc_Q_seta_less_one) 
    );	
	
 always@(posedge CLK or negedge RST ) // calculating LOC_Q
  begin								 
	if(!RST)
	 begin
		loc_Q <= 32'd0;
	 end
	
	else
	 begin
	    if(En_CR_PLL)
		 begin
			if(seta_condition[31])
			 begin
				loc_Q <= seta_final_reg ;
			 end
			else
			 begin
				loc_Q <= loc_Q_seta_less_one ;
			 end
		 end
		else
		 begin
			loc_Q <= loc_Q ;
		 end
		
	 end
  
  end 
  
 Addition_sub U3_LOC    // calculating   LOC = loc_I + loc_Q 
   (
	 .a_operand  (32'h3f800000),
	 .b_operand  (loc_Q), 
	 .AddBar_Sub (1'b0),	
	 .result     (LOC_wire) 
	);	
	  
 always@(posedge CLK or negedge RST ) // reg LOC
   begin								 
	 if(!RST)
	  begin
		 LOC_reg <= 32'd0;
	  end
	
	 else
	  begin
		if(En_CR_PLL)
			LOC_reg <= LOC_wire ;
		else
			LOC_reg <= LOC_reg ;
	  end
  
   end  



 Flt_MUL I_out_ins 		// 		
	(											 
	 .a_operand (LOC_reg),
	 .b_operand (I_rx_symbols0_reg[0]),
	 .result (I_out)
	);
	
 Flt_MUL Q_out_ins 		// 	
	(											 
	 .a_operand (LOC_reg),
	 .b_operand (Q_rx_symbols0_reg[0]),
	 .result (Q_out)
	);	
 always@(posedge CLK or negedge RST ) // calculating the output 
   begin								 
	 if(!RST)
	  begin
		I_rx_symbols1<= 32'd0;
		Q_rx_symbols1<= 32'd0;
		CR_PLL_VALID <= 1'b0;
	  end
	
	 else
	  begin
		if(flag && En_CR_PLL)
		 begin
			I_rx_symbols1<= I_out;
			Q_rx_symbols1<= Q_out;
			CR_PLL_VALID <= 1'b1;
		 end
		
		else
		 begin
			I_rx_symbols1 <= I_rx_symbols1;
			Q_rx_symbols1 <= Q_rx_symbols1;
			CR_PLL_VALID <= 1'b0;
		 end
	  end
  
   end 
   

 always@(posedge CLK or negedge RST)
  begin
	 if(!RST)
	  begin
		 flag <=1'b0;
	  end
		
	 else
	  begin
		 if(En_CR_PLL)
		 	 flag<=1'b1;
		 else
			 flag<=flag;
	  end
  end  
endmodule