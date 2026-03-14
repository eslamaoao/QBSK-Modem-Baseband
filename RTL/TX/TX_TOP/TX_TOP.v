module TX_TOP
 (
	input wire DATA_IN,
	input wire CLK,RST,

	input  wire SI,
	input  wire SE,
	input  wire test_mode,
	input  wire scan_clk,
	input  wire scan_rst,
	output wire SO,
	
	output wire signed [3:0] RRC_OUT_I,
	output wire signed [3:0] RRC_OUT_Q
 
 );
 
 wire [3:0] edge_cnt_wire  ;
 wire capture_en_wire;

 wire edge_cnt_en_wire;
 wire lunch_en_wire;
 wire up_sample_en_wire;
 
 wire signed [1:0] I_wire ;
 wire signed [1:0] Q_wire ;
 
 wire signed [1:0] up_sample_Q_out_wire;
 wire signed [1:0] up_sample_I_out_wire;
 
 wire signed [3:0] RRC_OUT_I_wire;
 wire signed [3:0] RRC_OUT_Q_wire;
 


/////////////////////////////////////////////
// Muxing primary clock

mux2X1 U0_mux2X1 
(
.IN_0(CLK),
.IN_1(scan_clk),
.SEL(test_mode),
.OUT(CLK_M)
); 
////////////////////////////////////////////////
// Muxing resets

mux2X1 U2_mux2X1 (
.IN_0(RST),
.IN_1(scan_rst),
.SEL(test_mode),
.OUT(RST_M)
); 


 FSM_TX U0
	(
	.CLK(CLK_M),
	.RST(RST_M),
	.DATA_IN(DATA_IN),
	.edge_cnt(edge_cnt_wire),
	.capture_en(capture_en_wire),
	.edge_cnt_en(edge_cnt_en_wire),
	.up_sample_en (up_sample_en_wire)
	);
	
 Edge_counter U1
	(
	.CLK(CLK_M),
	.RST(RST_M),
	.edge_cnt_en(edge_cnt_en_wire),
	.lunch_en(lunch_en_wire),
	.edge_cnt(edge_cnt_wire)
	);
	
 I_Q_LUT U2
 (
 .CLK(CLK_M),
 .RST(RST_M),
 .lunch_en (lunch_en_wire),
 .capture_en(capture_en_wire),
 .DATA_IN(DATA_IN),
 .I(I_wire), 
 .Q(Q_wire)
 ); 
 
 
 Up_sample U3_I 
 (
  .CLK (CLK_M),
  .RST (RST_M),
  .up_sample_en (up_sample_en_wire),
  .symbol (I_wire),
  .up_sample_out (up_sample_I_out_wire)
 );
 
 Up_sample U3_Q 
 (
  .CLK (CLK_M),
  .RST (RST_M),
  .up_sample_en (up_sample_en_wire),
  .symbol (Q_wire),
  .up_sample_out (up_sample_Q_out_wire)
 );
 
 
 RRC U4_I
 (
 .CLK (CLK_M),
 .RST (RST_M),
 .RRC_IN (up_sample_I_out_wire),    
 .RRC_OUT(RRC_OUT_I) 

 );
 
 RRC U4_Q
 (
 .CLK (CLK_M),
 .RST (RST_M),
 .RRC_IN (up_sample_Q_out_wire),    
 .RRC_OUT(RRC_OUT_Q) 

 );

endmodule 
