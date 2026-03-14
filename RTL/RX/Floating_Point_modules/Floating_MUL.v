

module Flt_MUL(
		input wire  [31:0] a_operand,
		input wire  [31:0] b_operand,
		output reg [31:0] result
		);

wire sign,product_round,normalised;
wire Exception,Overflow,Underflow;
wire easy_out;
wire [8:0] exponent,sum_exponent;
wire [22:0] product_mantissa;
wire [23:0] operand_a,operand_b;
wire [47:0] product,product_normalised; //48 Bits

reg [31:0] a_operand_reg;
reg [31:0] b_operand_reg;
//reg [31:0] result_reg;


/*
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		a_operand_reg<= 32'd0;
		b_operand_reg<= 32'd0;
	 end
	else
	 begin
		a_operand_reg <= a_operand;
		b_operand_reg <= b_operand;
	 end
 end
*/


assign sign = a_operand[31] ^ b_operand[31];

//Exception flag sets 1 if either one of the exponent is 255.
assign Exception = (&a_operand[30:23]) | (&b_operand[30:23]);

assign easy_out = (|a_operand[30:23]) & (|b_operand[30:23]);

//Assigining significand values according to Hidden Bit.
//If exponent is equal to zero then hidden bit will be 0 for that respective significand else it will be 1

assign operand_a = (|a_operand[30:23]) ? {1'b1,a_operand[22:0]} : {1'b0,a_operand[22:0]};

assign operand_b = (|b_operand[30:23]) ? {1'b1,b_operand[22:0]} : {1'b0,b_operand[22:0]};

assign product = operand_a * operand_b;			//Calculating Product

assign product_round = |product_normalised[22:0];  //Ending 22 bits are OR'ed for rounding operation.

assign normalised = product[47] ? 1'b1 : 1'b0;	

assign product_normalised = normalised ? product : product << 1;	//Assigning Normalised value based on 48th bit

//Final Manitssa.
assign product_mantissa = product_normalised[46:24] + (product_normalised[23] & product_round); 


assign sum_exponent = a_operand[30:23] + b_operand[30:23];

assign exponent = sum_exponent - 8'd127 + normalised;

assign Overflow = ((exponent[8] & !exponent[7]) ) ; //If overall exponent is greater than 255 then Overflow condition.
//Exception Case when exponent reaches its maximu value that is 384.

//If sum of both exponents is less than 127 then Underflow condition.
assign Underflow = ((exponent[8] & exponent[7]) ) ? 1'b1 : 1'b0; 

always @(*) 
 begin

	if (Exception)
		result = 32'd0;
	else if (Overflow)
		result = {sign, 8'hFF, 23'd0};
	else if (Underflow)
		result =  32'd0;
	else if (!easy_out)
		result =  32'd0;
	else
		result = {sign, exponent[7:0], product_mantissa};

 end

//assign result = result_reg ; 
endmodule