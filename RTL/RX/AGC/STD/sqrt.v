module sqrt32(
	input wire clk,reset,
	input wire [31:0] x,
	input wire sqrt_en,
	output reg sqrt_done, 
	output reg sqrt_done_for_fifo,
	output reg [8:0]acc

);
 reg sqrt_en1,sqrt_en2,sqrt_en3;
 always@(posedge clk or negedge reset)
   begin
	if(!reset)
	 begin
		sqrt_en1 <= 1'd0;
		sqrt_en2 <= 1'd0;
		sqrt_en3 <= 1'd0;
	 end
	else
	 begin
		sqrt_en1 <= sqrt_en;
		sqrt_en2 <= sqrt_en1;
		sqrt_en3 <=sqrt_en2;
	 end
   end
   // acc holds the accumulated result, and acc2 is the accumulated
   // square of the accumulated result.
   reg [31:0] acc2;

   // Keep track of which bit I'm working on.
    reg [4:0]  bitl;
    wire [15:0] bit_d;
    wire [31:0] bit2;
	
	assign bit2  = 1 << (bitl << 1);
	assign bit_d = 1 << bitl;

  

   // guess holds the potential next values for acc, and guess2 holds
   // the square of that guess. The guess2 calculation is a little bit
   // subtle. The idea is that:
   //
   //      guess2 = (acc + bit_d) * (acc + bit_d)
   //             = (acc * acc) + 2*acc*bit_d + bit_d*bit_d
   //             = acc2 + 2*acc*bit_d + bit2
   //             = acc2 + 2 * (acc<<bit_d) + bit2
   //
   // This works out using shifts because bit_d and bit2 are known to
   // have only a single bit in them.
   wire [15:0] guess ;
   wire [31:0] guess2;
   
   assign guess = acc | bit_d;
   assign guess2  = acc2 + bit2 + ((acc << bitl) << 1);

reg flag;
always @(posedge clk or negedge reset)
   if (!reset) 
     begin
		 acc <= 9'd0;
		 acc2 <= 32'd0;
		 bitl <= 5'd15;
		 
     end 
  else 
   begin
	if (flag)
	 begin
		if (guess2 <= x) 
	  begin
	    acc  <= guess;
	    acc2 <= guess2;
		
	  end
	 bitl <= bitl - 5'd1;
	 end
	
	else
	 begin
		 acc <= 9'd0;
		 acc2 <= 32'd0;
		 bitl <= 5'd15;
		
	 end
   end
  

  reg [4:0]counter;
  
  always@(posedge clk or negedge reset)
   begin
	if(!reset)
	 begin
		counter <= 5'd0;
		flag <= 1'b0;
		sqrt_done <= 1'b0;
		sqrt_done_for_fifo <= 1'b0;
	 end
	 
	else
	 begin
		if(sqrt_en3 || flag) 
		 begin
			if (counter == 5'd15)
			 begin
				flag <= 1'b0;
				counter <= 5'd0;
				sqrt_done <= 1'b1;
				sqrt_done_for_fifo <= 1'b1;
			 end
				
			else
			 begin
				counter <= counter+ 5'd1;
				flag <= 1'b1;
				sqrt_done <= 1'b0;
				sqrt_done_for_fifo <= sqrt_done_for_fifo;
			 end
		 end
		 
		else
		 begin
			flag <= 1'b0;
			counter <= 5'd0;
			sqrt_done <= 1'b0;
			sqrt_done_for_fifo <= sqrt_done_for_fifo;
		 end
		
	 end
   end

endmodule 

/*
// this define is only used for readability
`define NUMBER_OF_INTEGER_BITS_DISCARDED (2*(NUMBER_OF_BLOCKS-i))



// this module calculates the integer sqrt of an input in floor(N/2)+1 cycles, where N is the number of input bits
// it is also fully pipelined, capable of accepting a new integer every clock cycle
module sqrt #(parameter INTEGER_INPUT_WIDTH = 33) (
    input wire [INTEGER_INPUT_WIDTH-1:0] integer_input,
    //output wire [(INTEGER_INPUT_WIDTH/2+1):0] remainder,
    output wire [(INTEGER_INPUT_WIDTH/2-1):0] result,
	output reg output_valid_reg,
    input wire reset,
    input wire clk,
	input wire sqrt_en
  );

reg output_valid_reg1,output_valid_reg2,output_valid_reg3; // delay the output valid 
wire [(INTEGER_INPUT_WIDTH/2+1):0] remainder;
  localparam NUMBER_OF_BLOCKS = INTEGER_INPUT_WIDTH/2;

reg sqrt_en_reg;
  // first, we generate an interconnect chain to connect together all of the sqrt_remainder modules
  // these need to have specific widths, or we will get lots of synthesis errors
  genvar i;
  generate
    for (i=NUMBER_OF_BLOCKS-1; i >= 0; i=i-1) begin : interconnect_chain
      wire [INTEGER_INPUT_WIDTH-1 - `NUMBER_OF_INTEGER_BITS_DISCARDED:0] integer_interconnect;
      wire [NUMBER_OF_BLOCKS-1+2 - i:0] remainder_interconnect ;
      wire [NUMBER_OF_BLOCKS-1 - i:0] result_interconnect;
    end 
  endgenerate

  // now we simply attach the modules together, with the initial conditions specified for the first block only
  generate 
    for (i = NUMBER_OF_BLOCKS-1; i >= 0; i=i-1) begin : sqrt_chain
      if (i == (NUMBER_OF_BLOCKS-1)) begin // if this is the first block
        sqrt_remainder #(.RADICAND_WIDTH(INTEGER_INPUT_WIDTH), .STAGE_NUMBER(i)) inst (
            .reset(reset),
            .clk(clk),

            .integer_input(integer_input), // feed the initial conditions to the chain
            .remainder_previous(2'b00),
            .result_previous(1'b0), 

            .integer_output(interconnect_chain[i].integer_interconnect),
            .remainder(interconnect_chain[i].remainder_interconnect),
            .result(interconnect_chain[i].result_interconnect)
        );
      end else begin
        sqrt_remainder #(.RADICAND_WIDTH(INTEGER_INPUT_WIDTH), .STAGE_NUMBER(i)) inst (
            .reset(reset),
            .clk(clk),

            .integer_input(interconnect_chain[i+1].integer_interconnect),
            .remainder_previous(interconnect_chain[i+1].remainder_interconnect),
            .result_previous(interconnect_chain[i+1].result_interconnect),

            .integer_output(interconnect_chain[i].integer_interconnect),
            .remainder(interconnect_chain[i].remainder_interconnect),
            .result(interconnect_chain[i].result_interconnect)
        );
      end
    end 
  endgenerate

  // delay the result so that we don't output garbage for the first two cycles
  reg [INTEGER_INPUT_WIDTH-1:0] pipeline_fill_delay;

  // // attach the outputs

  assign output_valid = (pipeline_fill_delay == (INTEGER_INPUT_WIDTH-1));
  assign result = output_valid ? interconnect_chain[0].result_interconnect : 0;
  assign remainder = output_valid ? interconnect_chain[0].remainder_interconnect : 0;
 
 always @(posedge clk or negedge reset) 
  begin
    if (reset == 1'b0)
	 begin
		output_valid_reg <= 0;
		output_valid_reg2 <= 0 ;
		output_valid_reg1 <= 0 ;
		output_valid_reg3 <= 0 ;
     end	 
    else 
	 begin
		output_valid_reg  <= output_valid_reg3;
		output_valid_reg3 <= output_valid_reg2;
		output_valid_reg2 <= output_valid_reg1;
		output_valid_reg1 <= output_valid;
     end
  end
 
 
 
  always @(posedge clk or negedge reset) 
  begin
    if (reset == 1'b0)
	 begin
		sqrt_en_reg <= 0 ;
     end	 
    else 
	 begin
		if(sqrt_en)
			sqrt_en_reg <= 1 ;
		else
			sqrt_en_reg <= sqrt_en_reg ;
     end
  end
 
 
 
 
  always @(posedge clk or negedge reset) 
  begin
    if (reset == 1'b0) pipeline_fill_delay <= 0;
    else 
	begin
	   if(!sqrt_en_reg)
	    begin
			pipeline_fill_delay <= 0;
		end
		
	   else
	    begin
			if (!output_valid) 
				pipeline_fill_delay <= pipeline_fill_delay + 1;
			else 
				pipeline_fill_delay <= pipeline_fill_delay ;
		end 
      

    end
  end

endmodule
*/