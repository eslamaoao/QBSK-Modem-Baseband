
module Division(
	input [31:0] a_operand,
	input [31:0] b_operand,
	output [31:0] result
);

wire sign;
wire Exception ;
wire [7:0] shift;
wire [7:0] exponent_a;
wire [31:0] divisor;
wire [31:0] operand_a;
wire [31:0] Intermediate_X0;
wire [31:0] Iteration_X0;
wire [31:0] Iteration_X1;
wire [31:0] Iteration_X2;
wire [31:0] Iteration_X3;
wire [31:0] solution;

wire [31:0] denominator;
wire [31:0] operand_a_change;

assign Exception = ((|a_operand) == 0) || ((|b_operand) == 0);

assign sign = a_operand[31] ^ b_operand[31];

assign shift = 8'd126 - b_operand[30:23];

assign divisor = {1'b0,8'd126,b_operand[22:0]};

assign denominator = divisor;

assign exponent_a = a_operand[30:23] + shift;

assign operand_a = {a_operand[31],exponent_a,a_operand[22:0]};

assign operand_a_change = operand_a;

//32'hC00B_4B4B = (-37)/17
Flt_MUL x0(32'hC00B_4B4B,divisor,Intermediate_X0);

//32'h4034_B4B5 = 48/17
Addition_sub X0(Intermediate_X0,32'h4034_B4B5,1'b0,Iteration_X0);

Iteration X1(Iteration_X0,divisor,Iteration_X1);

Iteration X2(Iteration_X1,divisor,Iteration_X2);

Iteration X3(Iteration_X2,divisor,Iteration_X3);

Flt_MUL END(Iteration_X3,operand_a,solution);

assign result = Exception ? 32'd0 : {sign,solution[30:0]};

endmodule

