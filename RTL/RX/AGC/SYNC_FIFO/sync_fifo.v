
module sync_fifo #(
  parameter D_SIZE = 16 ,                         // data size
  parameter F_DEPTH = 8  ,                        // fifo depth
  parameter P_SIZE = 9                            // pointer width
)
 (
   input                    clk,              // write domian operating clock
   input                    rst,             // write domian active low reset  
   input                    i_w_inc,              // write control signal 
   input                    i_r_inc,              // read control signal
   input   [D_SIZE-1:0]     i_w_data,             // write data bus 
   output  [D_SIZE-1:0]     o_r_data           // read data bus
  // output                   o_full,               // fifo full flag
   //output                   o_empty               // fifo empty flag

);

wire o_full,o_empty;
wire [P_SIZE-2:0] r_addr , w_addr ;
wire [P_SIZE-1:0] w2r_ptr , r2w_ptr ;

 
fifo_mem #(.F_DEPTH(F_DEPTH), .D_SIZE(D_SIZE), .P_SIZE(P_SIZE) ) 
u_fifo_mem (
.clk(clk),              
.rstn(rst),
.w_inc(i_w_inc),                             
.w_full(o_full),              
.w_addr(w_addr),            
.r_addr(r_addr),
.w_data(i_w_data),                        
.r_data(o_r_data)
); 

fifo_rd # (.P_SIZE(P_SIZE)) u_fifo_rd (
.clk(clk),              
.rstn(rst),             
.r_inc(i_r_inc),              
.wr_ptr(w2r_ptr),                
.rd_addr(r_addr),            
.rd_ptr(r2w_ptr),        
.empty(o_empty)
);


fifo_wr # (.P_SIZE(P_SIZE)) u_fifo_wr (            
.clk(clk),              
.rstn(rst),             
.w_inc(i_w_inc),            
.rd_ptr(r2w_ptr),                
.w_addr(w_addr),            
.w_ptr(w2r_ptr),        
.full(o_full)
);               



endmodule
