module STR_TOP 
 (
	input wire CLK,RST,
	input wire [31:0] I,
	input wire [31:0] Q,
	input wire STR_EN,
	output wire STR_valid,
	output wire [31:0] I_filtered_down_sampled,
	output wire [31:0] Q_filtered_down_sampled
	
 );
 
wire strob_flag_wire;
wire [31:0] W_wire;
wire [31:0] Mu_wire;
wire [31:0]I_filtered_wire;
wire [31:0]Q_filtered_wire;

Phase_detector U7_phase_detector
 ( 
	.CLK (CLK),
	.RST(RST),
	.strob_flag(strob_flag_wire),
	.I_filtered(I_filtered_wire),
	.Q_filtered(Q_filtered_wire),
	.W (W_wire)
 );


NCO U6_NCO
 (
	.CLK (CLK),
	.RST(RST),
	.W (W_wire),
	.STR_EN (STR_EN),
	.strob_flag (strob_flag_wire),
	.Mu(Mu_wire)
 );

 
interpolator U5_interpolator
 (
	.CLK (CLK),
	.RST(RST),
	.I(I),
	.Q(Q),
	.Mu(Mu_wire),
	.strob_flag (strob_flag_wire),
	.STR_EN(STR_EN),
	.I_filtered(I_filtered_wire),
	.Q_filtered(Q_filtered_wire)
 );
 
 
 Down_Sampler U8_Down_Samper
 (
	.CLK (CLK),
	.RST(RST),
	.strob_flag(strob_flag_wire),
	.I_filtered(I_filtered_wire),
	.Q_filtered(Q_filtered_wire),

	.Down_Sampler_valid(STR_valid),
	.I_filtered_down_sampled(I_filtered_down_sampled),
	.Q_filtered_down_sampled(Q_filtered_down_sampled)
 );

 

endmodule 