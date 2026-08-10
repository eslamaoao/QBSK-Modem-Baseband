
// ************************* Description *********************** //
//  This module is implemented to:-                              //
//   -- generate read address in binary code                     //
//   -- generate empty flag to overcome fifo underflow           //
// ************************************************************* //

module fifo_rd #(
  parameter P_SIZE = 4 ,                         // pointer width
  parameter WINDOW_WIDTH=8,
  parameter F_DEPTH = (2**WINDOW_WIDTH) + 38    // fifo depth
)
  (
   input  wire                     clk,              // read domian operating clock
   input  wire                     rstn,             // read domian active low reset 
   input  wire                     r_inc,              // read control signal 
   input  wire   [P_SIZE-1:0]      wr_ptr,        //  write pointer         
   output wire   [P_SIZE-2:0]      rd_addr,            // generated binary read address
   output wire                     empty,              // fifo empty flag
   output wire    [P_SIZE-1:0]     rd_ptr         // generate   write address

);

reg [P_SIZE-1:0]  rd_ptr_reg ;


always @(posedge clk or negedge rstn)
 begin
  if(!rstn)
   begin
    rd_ptr_reg <= 0 ;
   end
  else
    begin
	if(rd_ptr_reg == (F_DEPTH-1))
		rd_ptr_reg <= 0 ;
     else if (!empty && r_inc)
    rd_ptr_reg <= rd_ptr_reg + 1 ;
   end

 end


// generation of read address
assign rd_addr = rd_ptr_reg[P_SIZE-2:0] ;


// generation of empty flag
assign empty = (wr_ptr == rd_ptr_reg) ;

// generation of read_pointer
assign rd_ptr = rd_ptr_reg ;

endmodule
