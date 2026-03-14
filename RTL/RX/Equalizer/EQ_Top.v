
module EQ_Top #(parameter mu1=32'h38d1b717, parameter mu2 = 32'h358637bd, parameter Nswitch = 4999)
 (
	input wire EQ_Top_en,
	input wire [31:0]I_rx_symbols1,
	input wire [31:0]Q_rx_symbols1,
	
	input wire CLK,RST,
	
	output wire Eq_valid,
	output wire [31:0] real_equalizer_out,imag_equalizer_out
 );
 

 
 wire [31:0] real_error1_wire; 
 wire [31:0] imag_error1_wire; 
 wire [31:0] real_error2_wire; 
 wire [31:0] imag_error2_wire; 

 wire [31:0] real_y3_wire,imag_y3_wire;

 wire [31:0] real_final_y1_wire_i,imag_final_y1_wire_i;
 wire [31:0] real_final_y2_wire_i,imag_final_y2_wire_i;
 
 wire ffe_buffer_control_wire;

 wire Error_calc_valid_wire;
 
Equations #(.mu1(mu1),.mu2(mu2))
	EQ_U0
 (
	.real_equalizer_in (I_rx_symbols1),
	.imag_equalizer_in (Q_rx_symbols1),
	.Equations_en (EQ_Top_en),
	.CLK (CLK),
	.RST (RST),
	
	.real_error1 (real_error1_wire),
	.imag_error1 (imag_error1_wire),
	.real_error2 (real_error2_wire),
	.imag_error2 (imag_error2_wire),
	
	.Error_calc_valid (Error_calc_valid_wire),
	
	.real_y3_out (real_y3_wire),
	.imag_y3_out (imag_y3_wire),
	.Eq_valid(Eq_valid),
	.ffe_buffer_control(ffe_buffer_control_wire),
	.real_final_y1_wire (real_final_y1_wire_i),
	.imag_final_y1_wire (imag_final_y1_wire_i),
	.real_final_y2_wire (real_final_y2_wire_i),
	.imag_final_y2_wire (imag_final_y2_wire_i),
	.real_equalizer_out (real_equalizer_out),
	.imag_equalizer_out (imag_equalizer_out)
 );
 
 
 Error_calc #(.Nswitch (Nswitch))
	Eroro_clc_V0
 (
	.real_y1 (real_final_y1_wire_i),
	.real_y2 (real_final_y2_wire_i),
	.real_y3 (real_y3_wire),
	.imag_y1 (imag_final_y1_wire_i),
	.imag_y2 (imag_final_y2_wire_i),
	.imag_y3 (imag_y3_wire),
	
	.CLK (CLK),
	.RST (RST),	

	.Error_calc_en (ffe_buffer_control_wire),
	
	.Error_calc_valid (Error_calc_valid_wire),
	.real_error1 (real_error1_wire),
	.imag_error1 (imag_error1_wire),
	.real_error2 (real_error2_wire),
	.imag_error2 (imag_error2_wire)
 );
 
endmodule