
module variance #(
		parameter WIDTH=9,parameter WINDOW_WIDTH=8 ) // data input width
	(
		input wire reset,
        input wire clk,
        input wire  [WIDTH-1:0] data_in,
		input wire var_en,

		output reg var_valid,
        output reg  [31:0] data_out
        
        
		//output reg var_done
    );
	



     reg [16:0] rolling_sum;
    reg  [26:0] rolling_squares_sum;


	reg data_valid ;
	reg  clear;
	reg  clear_reg1;
	reg  clear_reg2;
	reg  clear_reg3;
	reg  clear_reg4;
	
    
   reg [25:0] mean_squared [2:0];
    reg [27:0] mean_of_squares [2:0];

    reg [WIDTH-1:0] data_in_delay [2:0];
    reg [18:0] data_in_squared [2:0];



    always @(posedge clk or negedge reset) begin
    	if (!reset ) 
		 begin
    		rolling_sum <= 0;
    		rolling_squares_sum <= 0;
			var_valid <= 0 ;
    		data_in_delay[0] <= 0; data_in_delay[1] <= 0; data_in_delay[2] <= 0;
    		data_in_squared[0] <= 0; data_in_squared[1] <= 0; data_in_squared[2] <= 0;
    		

    	 end 
		
		else if (var_en)
		 begin
			if (clear)
			 begin
				rolling_sum <= 0;
				var_valid <= 0 ;
				rolling_squares_sum <= 0;
				data_in_delay[0] <= 0; data_in_delay[1] <= 0; data_in_delay[2] <= 0;
				data_in_squared[0] <= 0; data_in_squared[1] <= 0; data_in_squared[2] <= 0;
		
				clear_reg4 <= 0 ;
			 end
			else 
			 begin
				data_in_delay[0] <= data_in;
				data_in_delay[1] <= data_in_delay[0];
				data_in_delay[2] <= data_in_delay[1]; // delay is required to keep data in sync with DSP output

				data_in_squared[0] <= data_in*data_in;
				data_in_squared[1] <= data_in_squared[0];
				data_in_squared[2] <= data_in_squared[1]; // pipeline DSP output
				
    		 if (data_valid) 
			  begin 
    			rolling_sum <= rolling_sum + data_in_delay[2] ;
    			rolling_squares_sum <= rolling_squares_sum + data_in_squared[2] ;

    			mean_squared[0] <= (rolling_sum >> WINDOW_WIDTH) * (rolling_sum >> WINDOW_WIDTH);
    			mean_squared[1] <= mean_squared[0];
    			mean_squared[2] <= mean_squared[1];

    			mean_of_squares[0] <= (rolling_squares_sum >> WINDOW_WIDTH);
    			mean_of_squares[1] <= mean_of_squares[0];
    			mean_of_squares[2] <= mean_of_squares[1];

    			data_out <= mean_of_squares[2] - mean_squared[2];
				var_valid <= 1 ;
				clear_reg4 <= 1 ;
				
    		  end 
			 else 
			  begin
    			// just load up the sums
    			rolling_sum <= rolling_sum + data_in_delay[2];
    			rolling_squares_sum <= rolling_squares_sum + data_in_squared[2];
    		  end
    	    end
		 end
		 
		else
		 begin
			rolling_sum <= 0;
    		rolling_squares_sum <= 0;
			var_valid <= 0 ;
    		data_in_delay[0] <= 0; data_in_delay[1] <= 0; data_in_delay[2] <= 0;
    		data_in_squared[0] <= 0; data_in_squared[1] <= 0; data_in_squared[2] <= 0;
		 end
    end

	
	always@(posedge clk or negedge reset)
	 begin
		if(!reset)
		 begin
			clear_reg3 <= 0 ;
			clear_reg2 <= 0 ;
			clear_reg1 <= 0 ;
			clear <= 0 ;
		 end
		else
		 begin
			clear_reg3 <= clear_reg4;
			clear_reg2 <= clear_reg3;
			clear_reg1 <= clear_reg2;
			clear 	   <= clear_reg1 ;
		 end
	 end
	 
	/*always@(posedge clk or negedge reset)
	
	 begin
		if(!reset)
		 begin
			var_done <= 0;
		 end
		else
		 begin
			if(counter == counter_max)
				var_done = 0 ;
			else
			 var_done = 1 ;
		 end
	 end */

reg [8:0] counter_1;
reg [3:0] counter_2 ;
reg flag ;

  always @(posedge clk or negedge reset) 
   begin
    	if (!reset ) 
		 begin
			counter_1 <= 9'd0;
			flag <= 1'b0;
		 end
		else
		 begin
			if(var_en)
			 begin
				if (counter_1 == 9'd255)
				 begin
					counter_1 <= 9'd0;
					flag <= 1'b1;
				 end
				else
				 begin
					counter_1 <= counter_1 + 9'd1;
					flag <= 1'b0;
				 end
			 end
		 end
   end
   
   
   
   	 always@(posedge clk or negedge reset)
 	 begin
		if(!reset)
		 begin
			data_valid <= 1'b0;
			counter_2 <= 4'd0;
		 end
		else
		 begin
			if(flag)
			 begin
				counter_2 <= 4'd4 ;
			 end
			else
			 begin
				if(counter_2==0)
					data_valid <= 0;
				else
				 begin
					counter_2 <= counter_2 - 1 ;
					data_valid <= 1;
				 end
			 end
			
		 end
					
	 end
endmodule
