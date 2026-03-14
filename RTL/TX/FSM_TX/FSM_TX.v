module FSM_TX
	(

	input wire CLK,RST,
	input wire DATA_IN,
	input wire [3:0]edge_cnt,

	output reg capture_en,
	output reg edge_cnt_en,
	output reg up_sample_en
	//output reg rrc_en

	);

	reg flag; // for lunching the symbol 

	localparam [1:0]       IDLE = 2'b01,
						   BUSY = 2'b10;
						   

	reg    [1:0] current_state,next_state ;

						  
	always@(posedge CLK or negedge RST)
	 begin
		if(!RST)
			begin
				current_state <= IDLE ;
			end
		else
			begin
				current_state <= next_state ;
			end
	 end
	 
	 
	 
	 
	always @(*)
	 begin
	  case(current_state)
		IDLE      : begin
						if(!DATA_IN) // start bit
							next_state = BUSY ;
						else
							next_state = IDLE ;
					end
					
		BUSY      : begin
					   next_state = BUSY;
					end
	 
	  
	  default :   	next_state = IDLE ;		 
	  
	  endcase
	end	


	// next_state logic
	always @(*)
	 begin
	  capture_en = 0 ;
	  edge_cnt_en = 0;
	  up_sample_en  = 0 ;
	  //rrc_en  = 0 ;
	  case(current_state)
	  IDLE     : begin
					capture_en = 0 ;
				 end
	  BUSY     : begin
					edge_cnt_en = 1; 
					
					if(edge_cnt == 4'd1) // turning on the up sampler
					 begin
						up_sample_en = 1 ;
					 end
					else
					 begin
						up_sample_en = 0 ;
					 end
					 
					 
					 
					 
				    if (edge_cnt == 4'd1 || edge_cnt == 4'd5) // capturing the input data
				     begin
						capture_en = 1;
				     end
				   
				    else
				     begin
						capture_en = 0;
				     end
				 
				 end	
	  
	  default  : begin
				 capture_en   = 0;
				 edge_cnt_en  = 0;
				 up_sample_en = 0;
				 //rrc_en  	  = 0;
				 end			  
	  endcase
	 end	
			
		
endmodule					 		