module Down_Sampler
 (
	input wire CLK,RST,
	input wire strob_flag,
	input wire [31:0] I_filtered,
	input wire [31:0] Q_filtered,

	output reg Down_Sampler_valid,
	output reg[31:0] I_filtered_down_sampled,
	output reg[31:0] Q_filtered_down_sampled
 );
 
 reg flag = 1'b1;
 reg [5:0]counter;
 reg counter_full;
 always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		flag <= 1'b0;
		Down_Sampler_valid <= 1'b0;
		I_filtered_down_sampled <=32'd0;
		Q_filtered_down_sampled <=32'd0;
	 end
	
	else
	 begin
		if(strob_flag && counter_full)
		 begin
			if(flag)
			 begin
				I_filtered_down_sampled <=I_filtered;
				Q_filtered_down_sampled <=Q_filtered;
				Down_Sampler_valid <= 1'b1;
				flag <= ~flag;
			 end
			else
			 begin
				flag <= ~flag;
				I_filtered_down_sampled <=I_filtered_down_sampled;
				Q_filtered_down_sampled <=Q_filtered_down_sampled;
				Down_Sampler_valid <= 1'b0;
			 end
		 end
		else
		
		 begin
			I_filtered_down_sampled <=I_filtered_down_sampled;
			Q_filtered_down_sampled <=Q_filtered_down_sampled;
			Down_Sampler_valid <= 1'b0;
		 end
	 
	 end
  
  end

 always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		counter <= 6'd0;
	 end
	
	else
	 begin
		if(~counter_full)
		 begin
			if(strob_flag)	
				counter <= counter + 1'd1 ;
			else
				counter <= counter ;
		 end
		 
		else
		 begin
			counter <= counter ;
		 end
	 end
		
  end
 

 always@(posedge CLK or negedge RST )
  begin
	if(!RST)
	 begin
		counter_full <= 1'b0;
	 end
	
	else
	 begin
		if (counter == 6'd39)
		 begin
			counter_full <= 1'b1;
		 end
		 
		else
		 begin
			counter_full <= counter_full;
		 end
	 end
  end
  
endmodule 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 