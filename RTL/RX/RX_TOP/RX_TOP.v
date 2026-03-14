module RX_TOP #( 
  parameter WIDTH=9, 
  parameter WINDOW_WIDTH=8,
  parameter D_SIZE =9 ,  // data size
  parameter F_DEPTH = (2**WINDOW_WIDTH) + 38   , // fifo depth
  parameter P_SIZE = 10,   // pointer width
  parameter bit_shift = 2,
  parameter precision = D_SIZE+ bit_shift,
  parameter mu1=32'h38d1b717, 
  parameter mu2 = 32'h358637bd,
  parameter Nswitch = 4999)
 (
	input wire CLK,RST,
	input wire matched_filter_en,
	input wire signed [3:0] I,
	input wire signed [3:0] Q,
	
	output wire out_valid,
	output wire rdata

	
 );
 
wire [31:0] real_equalizer_out_wire;
wire [31:0] imag_equalizer_out_wire;

wire [31:0] I_rx_symbols1_wire;
wire [31:0] Q_rx_symbols1_wire; 

wire STR_EN_wire;
wire strob_flag_wire;
wire STR_valid_wire;

wire [31:0] W_wire;
wire [31:0] Mu_wire;

wire [31:0] STR_I_IN_wire;
wire [31:0] STR_Q_IN_wire;

wire [31:0]I_filtered_wire;
wire [31:0]Q_filtered_wire;

wire [31:0] I_filtered_down_sampled_wire ;
wire [31:0] Q_filtered_down_sampled_wire ;

wire [8:0] AGC_IN_I_wire,AGC_IN_Q_wire;

wire [3:0]AGC_OUT_I_wire,AGC_OUT_Q_wire;
wire AGC_EN_wire;
wire AGC_VALID_wire;

wire CR_PLL_VALID_wire ;

matched_filter U0_I_matched_filter
(
	.CLK (CLK),
	.RST(RST),
	.matched_filter_en (matched_filter_en),
	.matched_filter_in (I),    

	.matched_filter_out (AGC_IN_I_wire),  //  {1 bit for sign,33 bit for value}
	.matched_filter_valid (AGC_EN_wire)
);

matched_filter U1_Q_matched_filter
(
	.CLK (CLK),
	.RST(RST),
	.matched_filter_en (matched_filter_en),
	.matched_filter_in (Q),    

	.matched_filter_out (AGC_IN_Q_wire)  //  {1 bit for sign,33 bit for value}
	//.matched_filter_valid (AGC_EN_wire)
);

agc_top #(
 .WIDTH(WIDTH),
 .WINDOW_WIDTH (WINDOW_WIDTH),
 .D_SIZE (D_SIZE) ,  // data size
 .F_DEPTH(F_DEPTH)   , // fifo depth
 .P_SIZE (P_SIZE),   // pointer width
 .bit_shift (bit_shift),
 .precision(precision) 
)	U2_AGC
(
	.CLK (CLK),
	.RST(RST),
	.AGC_IN_I (AGC_IN_I_wire),
	.AGC_IN_Q(AGC_IN_Q_wire),
	.AGC_EN(AGC_EN_wire),
	
	.AGC_VALID(AGC_VALID_wire), 
	.AGC_OUT_I(AGC_OUT_I_wire),
	.AGC_OUT_Q(AGC_OUT_Q_wire)
);

fx_to_flt U3_I_fx_to_Flt
 (
	.CLK (CLK),
	.RST(RST),
	.fx_to_flt_en (AGC_VALID_wire),
	.fx_in (AGC_OUT_I_wire),
	//.fx_to_flt_valid (STR_EN_wire),
	.flt_out (STR_I_IN_wire)
 );

fx_to_flt U4_Q_fx_to_Flt
 (
	.CLK (CLK),
	.RST(RST),
	.fx_to_flt_en (AGC_VALID_wire),
	.fx_in (AGC_OUT_Q_wire),
	.fx_to_flt_valid (STR_EN_wire),
	.flt_out (STR_Q_IN_wire)
 );
 
STR_TOP U5_Symbol_Timing_Recovery 
 (
	.CLK (CLK),
	.RST(RST),
	.I(STR_I_IN_wire),
	.Q(STR_Q_IN_wire),
	.STR_EN(STR_EN_wire),
	.STR_valid(STR_valid_wire),
	.I_filtered_down_sampled(I_filtered_down_sampled_wire),
	.Q_filtered_down_sampled(Q_filtered_down_sampled_wire)
	
 );

 
 CR_PLL U6_CR_PLL
 (
	.CLK (CLK),
	.RST(RST),
	.En_CR_PLL (STR_valid_wire),
	.I_rx_symbols0(I_filtered_down_sampled_wire),
	.Q_rx_symbols0(Q_filtered_down_sampled_wire),
	
	.CR_PLL_VALID(CR_PLL_VALID_wire),
	.I_rx_symbols1(I_rx_symbols1_wire),
	.Q_rx_symbols1(Q_rx_symbols1_wire)
 );
 
 
 
EQ_Top #(.mu1(mu1),.mu2(mu2),.Nswitch(Nswitch))
	U7_Equalizer
 (
	.EQ_Top_en (CR_PLL_VALID_wire),
	.I_rx_symbols1 (I_rx_symbols1_wire),
	.Q_rx_symbols1 (Q_rx_symbols1_wire),
	
	.CLK (CLK),
	.RST (RST),
	.Eq_valid (Eq_valid),
	.real_equalizer_out (real_equalizer_out_wire),
	.imag_equalizer_out (imag_equalizer_out_wire)
 );
 
 
Demodulator U8_demod
 (
	.CLK (CLK),
	.RST (RST),
	.Demod_en (Eq_valid),
	.I(real_equalizer_out_wire),
	.Q(imag_equalizer_out_wire),
	
	.out_valid (out_valid),
	.rdata (rdata)
	
 );
endmodule 
