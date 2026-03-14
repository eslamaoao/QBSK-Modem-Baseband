
// ************************* Description *********************** //
//  This module is implemented to:-                              //
//   -- generate write address in binary code                    //
//   -- generate full flag to overcome fifo overwrite            //
// ************************************************************* //

module fifo_wr #(
  parameter P_SIZE = 4  ,                        // pointer width
  parameter WINDOW_WIDTH=8,
  parameter F_DEPTH = (2**WINDOW_WIDTH) + 38    // fifo depth
)
  (
   input  wire                    clk,              // write domian operating clock
   input  wire                    rstn,             // write domian active low reset 
   input  wire                    w_inc,              // write control signal 
   input  wire  [P_SIZE-1:0]      rd_ptr,        // synced gray coded read pointer         
   output wire  [P_SIZE-2:0]      w_addr,             // generated binary write address
   output wire   [P_SIZE-1:0]      w_ptr,         // generated  write address [registered]
   output wire                    full                // fifo full flag

);

reg [P_SIZE-1:0]  w_ptr_reg ;

// increment binary pointer
always @(posedge clk or negedge rstn)
 begin
  if(!rstn)
   begin
    w_ptr_reg <= 0 ;
   end
 else 
  begin
	if(w_ptr_reg == (F_DEPTH-1))
		w_ptr_reg <= 0 ;
    else if(!full && w_inc)
    w_ptr_reg <= w_ptr_reg + 1 ;
 end
end


// generation of write address
assign w_addr = w_ptr_reg[P_SIZE-2:0] ;


// generation of write pointer
assign w_ptr= w_ptr_reg;


// generation of full flag
assign full = ((rd_ptr[P_SIZE-1]!= w_ptr_reg[P_SIZE-1]) && (rd_ptr[P_SIZE-2:0] == w_ptr_reg[P_SIZE-2:0])) ;



endmodule

