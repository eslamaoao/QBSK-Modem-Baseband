module Equations #(parameter mu1=32'h38d1b717, parameter mu2 = 32'h358637bd)
 (
	input wire [31:0] real_equalizer_in,imag_equalizer_in,
	input wire Equations_en,
	input wire CLK,RST,
	
	input wire [31:0] real_error1,imag_error1,
	input wire [31:0] real_error2,imag_error2,
	
	input wire Error_calc_valid,
	
	output wire [31:0]real_y3_out,imag_y3_out,
	
	output wire [31:0] real_final_y1_wire,imag_final_y1_wire,
	output wire [31:0] real_final_y2_wire,imag_final_y2_wire,
	output reg [31:0] real_equalizer_out,imag_equalizer_out,
	output reg ffe_buffer_control,
	output reg Eq_valid
 );
 
 wire [31:0] real_slicer;
 wire [31:0] imag_slicer;


 
 reg [31:0] real_y1_partial_reg ;
 reg [31:0] imag_y1_partial_reg ; 
 
 wire [31:0] real_y1_partial_wire ;
 wire [31:0] imag_y1_partial_wire ; 
 
 wire [31:0] real_y2_partial_wire ;
 wire [31:0] imag_y2_partial_wire ;
 
 reg [31:0] real_y2_partial_reg ;
 reg [31:0] imag_y2_partial_reg ;
 
 
 reg [31:0] real_FFE_buffer  ;
 reg [31:0] imag_FFE_buffer  ; 
 
 reg [31:0] real_FFE_buffer_d ;
 reg [31:0] imag_FFE_buffer_d ; 
 
 reg [31:0] real_FBE_buffer  ;
 reg [31:0] imag_FBE_buffer  ;
 
 reg [31:0] real_FBE_buffer_d ;
 reg [31:0] imag_FBE_buffer_d ;

 wire [31:0]  real_final_FFE_COEFS_2_wire ;
 reg  [31:0]  real_final_FFE_COEFS_2_reg  ;
 
 wire [31:0]  imag_final_FFE_COEFS_2_wire ;
 reg  [31:0]  imag_final_FFE_COEFS_2_reg  ;
 
 
 wire [31:0]  real_final_FBE_COEFS_2_wire ;
 reg  [31:0]  real_final_FBE_COEFS_2_reg  ;
 
 wire [31:0]  imag_final_FBE_COEFS_2_wire ;
 reg  [31:0]  imag_final_FBE_COEFS_2_reg  ;
 

////////////////////////////////////////////////////////
///////////// real FFE_buffer //////////////////////////
//////////////////////////////////////////////////////


 

always@(posedge CLK or negedge RST) // FFE_buffer 
 begin
	if(!RST)
	 begin
		real_FFE_buffer <= 32'd0;
		imag_FFE_buffer <= 32'd0;
		ffe_buffer_control <= 1'b0;
	 end
	 
	else 
	 begin
		if (Equations_en)
		 begin
			real_FFE_buffer <= real_equalizer_in;
			imag_FFE_buffer <= imag_equalizer_in;
			ffe_buffer_control <= 1'b1;
		 end
		 
		else
		 begin
			real_FFE_buffer <= real_FFE_buffer;
			imag_FFE_buffer <= imag_FFE_buffer;
			ffe_buffer_control <= ffe_buffer_control;
		 end
	 end
	
	
	
 end 

always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_FFE_buffer_d<= 32'd0;
		imag_FFE_buffer_d<= 32'd0;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			real_FFE_buffer_d <= real_FFE_buffer;
			imag_FFE_buffer_d <= imag_FFE_buffer;
		 end
		 
		else
		 begin
			real_FFE_buffer_d <= real_FFE_buffer_d;
			imag_FFE_buffer_d <= imag_FFE_buffer_d;
		 end
		
	 end
	
 end

/////////////////////////////////////////////
//////////// FFE_coef //////////////////////
///////////////////////////////////////////

wire [31:0] real_FFE_coef_sub,imag_FFE_coef_sub ; 

Flt_MUL real_FEE_coef_ins  // mu1* real(error1)
(
    .a_operand(mu1),
    .b_operand(real_error1),
    .result(real_FFE_coef_sub)
); 


Flt_MUL imag_FFE_coef_ins  // mu1* imag(error1)
(
    .a_operand(mu1),
    .b_operand(imag_error1),
    .result(imag_FFE_coef_sub)
);

wire [31:0]imag_FFE_coef_sub_wire;
assign imag_FFE_coef_sub_wire = {~imag_FFE_coef_sub[31],imag_FFE_coef_sub[30:0]};

////////////// R1*R2 ///////////////////////////

wire [31:0]R1_R2_FFE_coef_wire;

Flt_MUL R1_MUL_R1_ins 
(
    .a_operand(real_FFE_buffer_d),
    .b_operand(real_FFE_coef_sub),
    .result(R1_R2_FFE_coef_wire)
);

//////////////////// I1*I2 ////////////////////////////////////// 

wire [31:0]I1_I2_FFE_coef_wire;

Flt_MUL I1_MUL_I2_ins 
(
    .a_operand(imag_FFE_buffer_d),
    .b_operand(imag_FFE_coef_sub_wire),
    .result(I1_I2_FFE_coef_wire)
);


///////////////////////// real_final_FFE_COEFS ///////////////////////////

wire [31:0] real_final_ffe_coefs_wire; 



Addition_sub real_final_y1_ins
(
    .a_operand(R1_R2_FFE_coef_wire),
    .b_operand(I1_I2_FFE_coef_wire),
    .AddBar_Sub(1'b1),
    .result(real_final_ffe_coefs_wire)
);
 
 
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_final_FFE_COEFS_2_reg<= 32'h3f800000;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			real_final_FFE_COEFS_2_reg<= real_final_FFE_COEFS_2_wire;
		 end
		 
		else
		 begin
			real_final_FFE_COEFS_2_reg<= real_final_FFE_COEFS_2_reg;
		 end
	 end
	
 end
 


Addition_sub real_final_ffe_coefs_ins 
(
    .a_operand(real_final_FFE_COEFS_2_reg),
    .b_operand(real_final_ffe_coefs_wire),
    .AddBar_Sub(1'b0),
    .result(real_final_FFE_COEFS_2_wire)
);
 



////////////////////////////////////////////////////////
///////////// imag FFE_coeff //////////////////////////
//////////////////////////////////////////////////////



////////////// I1*R2 ///////////////////////////

wire [31:0]I1_R2_FFE_coef_wire;



Flt_MUL I1_MUL_R2_ins 
(
    .a_operand(imag_FFE_buffer_d),
    .b_operand(real_FFE_coef_sub),
    .result(I1_R2_FFE_coef_wire)
);


//////////////////// I2*R1 ////////////////////////////////////// 

wire [31:0]I2_R1_FFE_coef_wire;

Flt_MUL I2_MUL_R1_ins 
(
    .a_operand(real_FFE_buffer_d),
    .b_operand(imag_FFE_coef_sub_wire),
    .result(I2_R1_FFE_coef_wire)
);


///////////////////////// imag_final_FFE_COEFS ///////////////////////////

wire [31:0] imag_final_ffe_coefs_wire; 
reg [31:0] imag_final_ffe_coefs_reg ; 


Addition_sub img_fn_ffe_ins
(
    .a_operand(I1_R2_FFE_coef_wire),
    .b_operand(I2_R1_FFE_coef_wire),
    .AddBar_Sub(1'b0),
    .result(imag_final_ffe_coefs_wire)
);


integer n_2,n_3;
 
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		imag_final_FFE_COEFS_2_reg<= 32'h0;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			imag_final_FFE_COEFS_2_reg<= imag_final_FFE_COEFS_2_wire;
		 end
		 
		else
		 begin
			imag_final_FFE_COEFS_2_reg<= imag_final_FFE_COEFS_2_reg;
		 end
	 end
	
 end
 
Addition_sub img_fn_ffe2_ins 
(
    .a_operand(imag_final_FFE_COEFS_2_reg),
    .b_operand(imag_final_ffe_coefs_wire),
    .AddBar_Sub(1'b0),
    .result(imag_final_FFE_COEFS_2_wire)
);



////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////// FBE_coef /////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////


wire [31:0] real_FBE_coef_sub,imag_FBE_coef_sub,imag_FBE_coef_sub_sub; 
  

Flt_MUL real_FBE_coef_ins  // mu2* real(error2)
(
    .a_operand(mu2),
    .b_operand(real_error2),
    .result(real_FBE_coef_sub)
); 


Flt_MUL imag_FBE_coef_ins  // mu2* imag(error2)
(
    .a_operand(mu2),
    .b_operand(imag_error2),
    .result(imag_FBE_coef_sub_sub)
);

assign imag_FBE_coef_sub = {~imag_FBE_coef_sub_sub[31],imag_FBE_coef_sub_sub[30:0]};


////////////////////////////////////////////////////////
///////////// real FBE_coeff //////////////////////////
//////////////////////////////////////////////////////




////////////// R1*R2 ///////////////////////////

wire [31:0]R1_R2_FBE_coef_wire;


Flt_MUL rl_fbe_ins 
(
    .a_operand(real_FBE_buffer_d),
    .b_operand(real_FBE_coef_sub),
    .result(R1_R2_FBE_coef_wire)
);



//////////////////// I1*I2 ////////////////////////////////////// 

wire [31:0]I1_I2_FBE_coef_wire;

Flt_MUL rl1_fbe_ins 
(
    .a_operand(imag_FBE_buffer_d),
    .b_operand(imag_FBE_coef_sub),
    .result(I1_I2_FBE_coef_wire)
);


///////////////////////// real_final_FBE_COEFS ///////////////////////////

wire [31:0] real_final_fbe_coefs_wire ; 


Addition_sub rl_fn_fbe_ins 
(
    .a_operand(R1_R2_FBE_coef_wire),
    .b_operand(I1_I2_FBE_coef_wire),
    .AddBar_Sub(1'b1),
    .result(real_final_fbe_coefs_wire)
);


integer n_8,n_9;
 
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_final_FBE_COEFS_2_reg<= 32'd0;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			real_final_FBE_COEFS_2_reg<= real_final_FBE_COEFS_2_wire;
		 end
		 
		else
		 begin
			real_final_FBE_COEFS_2_reg<= real_final_FBE_COEFS_2_reg;
		 end
	 end
	
 end
 


Addition_sub rl_fn_fbe2_ins 
(
    .a_operand(real_final_FBE_COEFS_2_reg),
    .b_operand(real_final_fbe_coefs_wire),
    .AddBar_Sub(1'b0),
    .result(real_final_FBE_COEFS_2_wire)
);
 



////////////////////////////////////////////////////////
///////////// imag FBE_coeff //////////////////////////
//////////////////////////////////////////////////////




////////////// I1*R2 ///////////////////////////

wire [31:0]I1_R1_FBE_coef_wire;

Flt_MUL img_fbe_ins 
(
    .a_operand(imag_FBE_buffer_d),
    .b_operand(real_FBE_coef_sub),
    .result(I1_R1_FBE_coef_wire)
);



//////////////////// R1*I2 ////////////////////////////////////// 

wire [31:0]I1_R2_FBE_coef_wire;

Flt_MUL img1_fbe_ins 
(
    .a_operand(real_FBE_buffer_d),
    .b_operand(imag_FBE_coef_sub),
    .result(I1_R2_FBE_coef_wire)
);


///////////////////////// imag_final_FBE_COEFS ///////////////////////////

wire [31:0] imag_final_fbe_coefs_wire ; 
 


Addition_sub img_fn_fbe_ins (
    .a_operand(I1_R1_FBE_coef_wire),
    .b_operand(I1_R2_FBE_coef_wire),
	.AddBar_Sub(1'b0),
    .result(imag_final_fbe_coefs_wire)
);


 
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		imag_final_FBE_COEFS_2_reg<= 32'd0;
	 end
	
	else
	 begin
	 	if (Equations_en)
		 begin
			imag_final_FBE_COEFS_2_reg<= imag_final_FBE_COEFS_2_wire;
		 end
		 
		else
		 begin
			imag_final_FBE_COEFS_2_reg<= imag_final_FBE_COEFS_2_reg;
		 end
	 end
	
 end
 


Addition_sub img_fn_fbe2_ins 
(
    .a_operand(imag_final_FBE_COEFS_2_reg),
    .b_operand(imag_final_fbe_coefs_wire),
    .AddBar_Sub(1'b0),
    .result(imag_final_FBE_COEFS_2_wire)
);

always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_FBE_buffer <= 32'd0;
		imag_FBE_buffer <= 32'd0;
	 end 
	
	else if (ffe_buffer_control && Equations_en )
	 begin
		real_FBE_buffer <= real_y3_out ;
		imag_FBE_buffer <= imag_y3_out ;
	 end
	 
	else
	 begin
		real_FBE_buffer <= real_FBE_buffer ;
		imag_FBE_buffer <= imag_FBE_buffer ;
	 end

 end
 
/////////////////// FBE buffer delay ///////////////////


always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_FBE_buffer_d<= 32'd0;
		imag_FBE_buffer_d<= 32'd0;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			real_FBE_buffer_d <= real_FBE_buffer;
			imag_FBE_buffer_d <= imag_FBE_buffer;
		 end
		 
		else
		 begin
			real_FBE_buffer_d <= real_FBE_buffer_d;
			imag_FBE_buffer_d <= imag_FBE_buffer_d;	
		 end
	 end
	
 end


////////////////////////////////////////////////////////////////
///////////////// y1 R1*R2 ////////////////////////////////////
//////////////////////////////////////////////////////////////



always@(posedge CLK or negedge RST)  
 begin
	if(!RST)
	 begin
		real_y1_partial_reg <= 32'h0;
		imag_y1_partial_reg <= 32'd0;
	 end
	 
	else
	 begin
		if (Equations_en)
		 begin
			real_y1_partial_reg <= real_y1_partial_wire;
			imag_y1_partial_reg <= imag_y1_partial_wire;
		 end
		 
		else
		 begin
			real_y1_partial_reg <= real_y1_partial_reg;
			imag_y1_partial_reg <= imag_y1_partial_reg;
		 end
	 end
		

	
 end
 

Flt_MUL real_y1_ins 
(
    .a_operand(real_final_FFE_COEFS_2_wire),
    .b_operand(real_FFE_buffer),
    .result(real_y1_partial_wire)
);

///////////////////////////////////////////////////////////////////
////////////////// y1 I1 * I2 ////////////////////////////////////
/////////////////////////////////////////////////////////////////


Flt_MUL imag_y1_ins 
(
    .a_operand(imag_final_FFE_COEFS_2_wire),
    .b_operand(imag_FFE_buffer),
    .result(imag_y1_partial_wire)
);

//////////////////////////////////////////////////////////////////////
//////////// real_final_y1 //////////////////////////////////////////
////////////////////////////////////////////////////////////////////

Addition_sub real_final_y1_ins_1 (
    .a_operand(real_y1_partial_reg),
    .b_operand(imag_y1_partial_reg),
    .AddBar_Sub(1'b0),
    .result(real_final_y1_wire)
);

////////////////////////////////////////////////////////////////
///////////////// y1 I2 * R1 //////////////////////////////////
//////////////////////////////////////////////////////////////
  
wire [31:0] I1_MUL_R2_wire ;
reg [31:0] I1_MUL_R2_reg ;

reg [31:0] I2_MUL_R1_reg ;
wire [31:0] I2_MUL_R1_wire ;


always@(posedge CLK or negedge RST)  
 begin
	if(!RST)
	 begin
		I1_MUL_R2_reg <= 32'd0;
		I2_MUL_R1_reg <= 32'd0;
	 end
	 
	else
	 begin
		if (Equations_en)
		 begin
			I1_MUL_R2_reg <= I1_MUL_R2_wire;
			I2_MUL_R1_reg <= I2_MUL_R1_wire;
		 end
		 
		else
		 begin
			I1_MUL_R2_reg <= I1_MUL_R2_reg;
			I2_MUL_R1_reg <= I2_MUL_R1_reg;
		 end
     end
 end
Flt_MUL I1_R2_ins 
(
    .a_operand(imag_final_FFE_COEFS_2_wire),
    .b_operand(real_FFE_buffer),
    .result(I1_MUL_R2_wire)
);


////////////////////////////////////////////////////////////////
///////////////// y1 R2 * I1 //////////////////////////////////
//////////////////////////////////////////////////////////////

 
Flt_MUL I2_R1_ins 
(
	.a_operand(real_final_FFE_COEFS_2_wire),
	.b_operand(imag_FFE_buffer),
	.result(I2_MUL_R1_wire)
);






  

//////////////////////////////////////////////////////////////////////
//////////// imag_final_y1 //////////////////////////////////////////
////////////////////////////////////////////////////////////////////

Addition_sub imag_final_y1_ins (
    .a_operand(I1_MUL_R2_reg),
    .b_operand(I2_MUL_R1_reg),
    .AddBar_Sub(1'b0),
    .result(imag_final_y1_wire)
);


//////////////////////////////////////////////////////////////
/////////////////  y2 calculations //////////////////////////
////////////////////////////////////////////////////////////




////////////////////////////////////////////////////////////////
///////////////// y2 R1*R2 ////////////////////////////////////
//////////////////////////////////////////////////////////////




Flt_MUL real_y2_ins
(
	.a_operand(real_final_FBE_COEFS_2_wire),
	.b_operand(real_FBE_buffer),
	.result(real_y2_partial_wire)
);

always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_y2_partial_reg <= 32'd0;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			real_y2_partial_reg <= real_y2_partial_wire;
		 end
		 
		else
		 begin
			real_y2_partial_reg <= real_y2_partial_reg;
		 end
		
	 end
	
 end




///////////////////////////////////////////////////
/////////////////// y2 I1*I2 /////////////////////
/////////////////////////////////////////////////

Flt_MUL imag_y2_ins 
(
	.a_operand(imag_final_FBE_COEFS_2_wire),
	.b_operand(imag_FBE_buffer),
	.result(imag_y2_partial_wire)
);
  
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		imag_y2_partial_reg<= 32'd0;
	 end
	
	else
	 begin
		if (Equations_en)
		 begin
			imag_y2_partial_reg <= imag_y2_partial_wire;
		 end
		 
		else
		 begin
			imag_y2_partial_reg <= imag_y2_partial_reg;
		 end

	 end
	
 end


//////////////////////////////////////////////////////////////////////
//////////// real_final_y2 //////////////////////////////////////////
////////////////////////////////////////////////////////////////////

Addition_sub real_final_y2_ins (
    .a_operand(real_y2_partial_reg),
    .b_operand(imag_y2_partial_reg),
    .AddBar_Sub(1'b1),
    .result(real_final_y2_wire)
);
  
////////////////////////////////////////////////////////////////
///////////////// y2 I2 * R1 //////////////////////////////////
//////////////////////////////////////////////////////////////
  
wire [31:0] y2_I1_MUL_R2_wire ;
reg  [31:0] y2_I1_MUL_R2_reg  ;


Flt_MUL I2_R1__y2_ins 
(
	.a_operand(imag_final_FBE_COEFS_2_wire),
	.b_operand(real_FBE_buffer),
	.result(y2_I1_MUL_R2_wire)
);

always@(posedge CLK or negedge RST)  
 begin
	if(!RST)
	 begin
		y2_I1_MUL_R2_reg <= 32'd0;
	 end
	 
	else
	 begin
		if (Equations_en)
		 begin
			y2_I1_MUL_R2_reg <= y2_I1_MUL_R2_wire;
		 end
		 
		else
		 begin
			y2_I1_MUL_R2_reg <= y2_I1_MUL_R2_reg;
		 end
		
	 end
 end




////////////////////////////////////////////////////////////////
///////////////// y2 R2 * I1 //////////////////////////////////
//////////////////////////////////////////////////////////////
  
wire [31:0] y2_I2_MUL_R1_wire;
reg  [31:0] y2_I2_MUL_R1_reg  ;



Flt_MUL I1_R2_y2_ins 
(
	.a_operand(real_final_FBE_COEFS_2_wire),
	.b_operand(imag_FBE_buffer),
	.result(y2_I2_MUL_R1_wire)
);


always@(posedge CLK or negedge RST)  
 begin
	if(!RST)
	 begin
		y2_I2_MUL_R1_reg <= 32'd0;
	 end
	 
	else
	 begin
		if (Equations_en)
		 begin
			y2_I2_MUL_R1_reg <= y2_I2_MUL_R1_wire;
		 end
		 
		else
		 begin
			y2_I2_MUL_R1_reg <= y2_I2_MUL_R1_reg;
		 end
		
	 end
 end
 



//////////////////////////////////////////////////////////////////////
//////////// imag_final_y2 //////////////////////////////////////////
////////////////////////////////////////////////////////////////////

Addition_sub imag_final_y2_ins (
    .a_operand(y2_I2_MUL_R1_reg),
    .b_operand(y2_I1_MUL_R2_reg),
    .AddBar_Sub(1'b0),
    .result(imag_final_y2_wire)
);


/////////////////////////////////////////////
///////////// Slicer ///////////////////////
///////////////////////////////////////////



Addition_sub slicer_real_y2_y1 (
    .a_operand(real_final_y1_wire),
    .b_operand(real_final_y2_wire),
    .AddBar_Sub(1'b1),
    .result(real_slicer)
);

Addition_sub slicer_imag_y2_y1 (
    .a_operand(imag_final_y1_wire),
    .b_operand(imag_final_y2_wire),
    .AddBar_Sub(1'b1),
    .result(imag_slicer)
);


assign real_y3_out = (real_slicer[31]) ? 32'hbf800000:32'h3f800000;
assign imag_y3_out = (imag_slicer[31]) ? 32'hbf800000:32'h3f800000;


//////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////// output //////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////


reg flagg;
always@(posedge CLK or negedge RST)
  begin
	 if(!RST)
	  begin
		 flagg <=1'b0;
	  end
		
	 else
	  begin
		 if(ffe_buffer_control && Equations_en)
		 	 flagg<=1'b1;
		 else
			 flagg<=flagg;
	  end
  end  
  
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		real_equalizer_out <= 32'd0;
		imag_equalizer_out <= 32'd0;
		Eq_valid<=1'b0;
	 end
	else 
	 begin
		if(ffe_buffer_control && Equations_en && flagg)
		 begin
			real_equalizer_out <= real_slicer ;
			imag_equalizer_out <= imag_slicer ;
			Eq_valid<=1'b1;
		 end
		else
		 begin
			real_equalizer_out <= real_equalizer_out ;
			imag_equalizer_out <= imag_equalizer_out ;
			Eq_valid<=1'b0;
		 end
		
	 end
	 
 end


endmodule 





