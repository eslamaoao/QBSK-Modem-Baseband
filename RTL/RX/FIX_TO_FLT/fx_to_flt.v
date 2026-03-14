module fx_to_flt
 (
	input wire CLK,RST,
	input wire fx_to_flt_en,
	input wire signed [3:0] fx_in,
	
	output reg fx_to_flt_valid,
	output wire [31:0] flt_out
 );
	

 reg [31:0] flt_out_reg;
// wire [31:0]flt_out_wire;
 
 always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		flt_out_reg <= 32'd0;
		fx_to_flt_valid <= 1'b0;
	 end
	else
	 begin
		if(fx_to_flt_en)
		 begin
			fx_to_flt_valid <= 1'b1;
			case(fx_in)
		
			 4'd0:  flt_out_reg <= 32'h00000000; // 0
			 4'd1:  flt_out_reg <= 32'h3f800000;// 1
			 4'd2:  flt_out_reg <= 32'h40000000;// 2
			 4'd3:  flt_out_reg <= 32'h40400000;// 3
			 4'd4:  flt_out_reg <= 32'h40800000;// 4
			 4'd5:  flt_out_reg <= 32'h40a00000;// 5
			 4'd6:  flt_out_reg <= 32'h40c00000;// 6
			 4'd7:  flt_out_reg <= 32'h40e00000;// 7
			-4'd1:  flt_out_reg <= 32'hbf800000;// -1
			-4'd2:  flt_out_reg <= 32'hc0000000;// -2
			-4'd3:  flt_out_reg <= 32'hc0400000;// -3
			-4'd4:  flt_out_reg <= 32'hc0800000;// -4
			-4'd5:  flt_out_reg <= 32'hc0a00000;// -5
			-4'd6:  flt_out_reg <= 32'hc0c00000;// -6
			-4'd7:  flt_out_reg <= 32'hc0e00000;// -7
			 
			 default: flt_out_reg <= 32'h00000000;
		 
		 endcase
		 end
		 
		else
			flt_out_reg <= 32'd0;
	 end

  end
  
  /*always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		flt_out <= 32'd0;
	 end
	else
	 begin
		flt_out <= flt_out_wire;
	 end
  end */
  
  Flt_MUL  flt_out_div_by_scale
	(
	 .a_operand (flt_out_reg),
	 .b_operand (32'h3e800000), //0.25
	 .result (flt_out)
	);
	
endmodule
