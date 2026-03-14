`timescale 1ns/1ps
module RX_TOP_tb ();

  parameter WIDTH=9;
  parameter WINDOW_WIDTH=8;
  parameter D_SIZE =9 ;  // data size
  parameter F_DEPTH = (2**WINDOW_WIDTH) + 38   ; // fifo depth
  parameter P_SIZE = 10;   // pointer width
  parameter bit_shift = 2;
  parameter precision = D_SIZE+ bit_shift;
  




reg CLK,RST;
reg signed [3:0] I;
reg signed [3:0] Q;
reg matched_filter_en;

wire out_valid;

	


  
 parameter CLOCK_PERIOD = 40 ; 

always  #(CLOCK_PERIOD/2) CLK= ~CLK;
 
integer outfile0_I;
integer outfile0_Q;
integer fd_I_rx_symbols1;
integer fd_Q_rx_symbols1;






initial
 begin
	outfile0_I=$fopen("TX_I.txt","r"); 
	outfile0_Q=$fopen("TX_Q.txt","r"); 
	
	
	fd_I_rx_symbols1 = $fopen("Data_Sim_I_rx_symbols1.txt", "w");	
	
		
	
	#CLOCK_PERIOD;
	CLK = 0 ;
	RST = 0 ;
	matched_filter_en=0;
	I = 32'd0;
	Q = 32'd0;
	#CLOCK_PERIOD;
	RST = 1 ;
 	#CLOCK_PERIOD;
	matched_filter_en = 1 ;
	
	
	 
	 while (! $feof(outfile0_I)) 
		begin //read until an "end of file" is reached.
		
		$fscanf(outfile0_I,"%d\n",I);
        $fscanf(outfile0_Q,"%d\n",Q); //scan each line and get the value as an hexadecimal
		#(CLOCK_PERIOD); // Wait for one clock cycle
		end
		
	
	
	#(CLOCK_PERIOD *4);
	#(CLOCK_PERIOD * 400);
	$stop;

end
		
always @(posedge out_valid)
 begin
		$fdisplay(fd_I_rx_symbols1, "%d", rdata);
		#(CLOCK_PERIOD);
		$fdisplay(fd_I_rx_symbols1, "%d", rdata);

		
 end




 
RX_TOP  #(.WIDTH(WIDTH),.WINDOW_WIDTH (WINDOW_WIDTH),.D_SIZE (D_SIZE) ,  // data size
	.F_DEPTH(F_DEPTH)   , // fifo depth
	. P_SIZE (P_SIZE),   // pointer width
  .bit_shift (bit_shift),
  .precision(precision)
  )DUT
 (
	.CLK (CLK),
	.RST(RST),
	.I(I),
	.Q(Q),
	.matched_filter_en(matched_filter_en),
	.out_valid(out_valid),
	.rdata(rdata)
 );
 
 endmodule 