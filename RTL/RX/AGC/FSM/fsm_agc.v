module fsm_agc
(
	input wire CLK,RST,
	input wire AGC_EN,
	input wire std_valid,
	input wire sqrt_done_for_fifo,
	//output reg clear,
	output reg div_en,
	output reg fifo_write,
	output reg fifo_read_reg
);
reg fifo_read_reg1,fifo_read_reg2;
  reg fifo_read;
	localparam [1:0]       IDLE = 2'b01,
						   busy = 2'b10;
						   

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
		IDLE    : begin
					if(AGC_EN)
						next_state = busy ;
					else
						next_state = IDLE ;
				  end
					
		busy    : begin
					next_state = busy ;		
			      end

	  
	  default :   	next_state = IDLE ;		 
	  
	  endcase
	end	


	// next_state logic
	always @(*)
	 begin
	  //clear 	 = 0 ;
	  div_en 	 = 0 ;
	  fifo_write = 0 ;
	  fifo_read  = 0 ;
	  case(current_state)
		IDLE    : begin
					div_en 	   = 0 ;
					fifo_write = 0 ;
					fifo_read  = 0 ;
					//clear 	   = 0 ;
				  end
						  
		busy    : begin
		
					fifo_write = 1 ;
					
					if(sqrt_done_for_fifo)
					 begin
						fifo_read = 1 ;
					 end
					else
					 begin
						fifo_read  = 0 ;
					 end
					 
					if(std_valid)
					 begin
						div_en 	   = 1 ;
					 end
					else
					 begin
						div_en 	   = 0 ;
					 end
					 
				  end
	 	
	  
		default : begin
					div_en 	   = 0 ;
					fifo_write = 0 ;
					fifo_read  = 0 ;
				  end			  
	  endcase
	 end

always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		fifo_read_reg <=1'b0;
		fifo_read_reg1 <=1'b0;
		fifo_read_reg2 <=1'b0;
	 end
	else
	 begin
		fifo_read_reg2 <=fifo_read;
		fifo_read_reg1 <=fifo_read_reg2;
		fifo_read_reg <=fifo_read_reg1;
	 end	 
	end
endmodule