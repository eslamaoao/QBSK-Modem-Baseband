
module standard_deviation_filter 
	#(parameter WIDTH=9, parameter WINDOW_WIDTH=8)
	(
		input wire  [WIDTH-1:0] data_in,
		output wire [WIDTH-1:0] data_out,
		
		input wire reset,
		input wire clk,
		input std_en,
		output wire done_sqrt,
		output wire sqrt_done_for_fifo
		
	);

	//wire [WIDTH*2-1:0] variance_out;
	wire [31:0] variance_out;
	wire var_valid_wire;

	variance #(.WIDTH(WIDTH), .WINDOW_WIDTH(WINDOW_WIDTH)) variance_inst (
		.data_in(data_in),
		.data_out(variance_out),
		.var_en (std_en),
		.var_valid(var_valid_wire),
		.reset(reset),
		.clk(clk)
	);
	
	sqrt32 sqrt_inst
		(
		 .clk (clk), 
		 .sqrt_en (var_valid_wire), 
		 .reset (reset), 
		 .x (variance_out), 
		 .sqrt_done (done_sqrt),
		 .sqrt_done_for_fifo(sqrt_done_for_fifo),
		 .acc(data_out)
		);

	
	/*sqrt #(.INTEGER_INPUT_WIDTH(18)) sqrt_inst (
		.integer_input(variance_out),
		.result(data_out),
		.reset(reset),
		.output_valid_reg (done_sqrt),
		.sqrt_en (var_valid_wire),
		.clk(clk)
	);
*/


endmodule