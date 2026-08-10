module agc_top #(
  parameter WIDTH=9, 
  parameter WINDOW_WIDTH=7,
  parameter D_SIZE =9 ,  // data size
  parameter F_DEPTH = (2**WINDOW_WIDTH) + 16   , // fifo depth ,38 is the number of clocks that std takes to give out the output 
  parameter P_SIZE = 9,   // pointer width
  parameter bit_shift = 2,
  parameter precision = D_SIZE+ bit_shift
  
)
(
	input wire CLK,RST,
	input wire signed [8:0] AGC_IN_I,
	input wire signed [8:0] AGC_IN_Q,
	input wire AGC_EN,
	output wire AGC_VALID, 
	output wire signed [3:0] AGC_OUT_I,
	output wire signed [3:0] AGC_OUT_Q
);

wire std_valid_wire;
wire div_en_wire;
wire fifo_write_wire;
wire fifo_read_wire;
wire [D_SIZE-1:0] std_out_wire;

wire [D_SIZE-1:0]fifo_out_wire_I;
wire [D_SIZE-1:0]fifo_out_wire_Q;


wire sqrt_done_for_fifo;

fsm_agc AGC_FSM
(
 .CLK (CLK),
 .RST(RST),
 .AGC_EN(AGC_EN),
 .std_valid(std_valid_wire),
 .sqrt_done_for_fifo (sqrt_done_for_fifo),
 .div_en(div_en_wire),
 .fifo_write(fifo_write_wire),
 .fifo_read_reg (fifo_read_wire)
);


standard_deviation_filter #(.WIDTH(WIDTH),.WINDOW_WIDTH(WINDOW_WIDTH)) AGC_STD
(
 .data_in (AGC_IN_I),
 .data_out(std_out_wire),
 .std_en (AGC_EN),
 .reset(RST),
 .clk(CLK),
 .done_sqrt(std_valid_wire),
 .sqrt_done_for_fifo(sqrt_done_for_fifo)
);
	
div #(.D_SIZE (D_SIZE),.bit_shift (bit_shift))AGC_DIV_I
(
 .CLK(CLK),
 .RST(RST),
 .div_en(div_en_wire),
 .a(fifo_out_wire_I),
 .b(std_out_wire),
 .fifo_en(fifo_read_wire),
 //.agc_valid (AGC_VALID),
 .out(AGC_OUT_I)
);

div #(.D_SIZE (D_SIZE),.bit_shift (bit_shift))AGC_DIV_Q
(
 .CLK(CLK),
 .RST(RST),
 .div_en(div_en_wire),
 .a(fifo_out_wire_Q),
 .b(std_out_wire),
 .agc_valid(AGC_VALID),
 .fifo_en(fifo_read_wire),
 .out(AGC_OUT_Q)
);



sync_fifo #(.D_SIZE (D_SIZE) ,.F_DEPTH(F_DEPTH),.P_SIZE(P_SIZE)) AGC_FIFO_I
 (
.clk (CLK),             
.rst (RST),             
.i_w_inc (fifo_write_wire),              // write control signal 
.i_r_inc (fifo_read_wire),              // read control signal
.i_w_data (AGC_IN_I),             	   // write data bus 
.o_r_data (fifo_out_wire_I)            			  // read data bus
);


sync_fifo #(.D_SIZE (D_SIZE) ,.F_DEPTH(F_DEPTH),.P_SIZE(P_SIZE)) AGC_FIFO_Q
 (
.clk (CLK),             
.rst (RST),             
.i_w_inc (fifo_write_wire),              // write control signal 
.i_r_inc (fifo_read_wire),              // read control signal
.i_w_data (AGC_IN_Q),             	   // write data bus 
.o_r_data (fifo_out_wire_Q)            			  // read data bus
);
endmodule 