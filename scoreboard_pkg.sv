package scoreboard_pkg;
import trans_pkg::*; 
import shared_pkg::*;
class  FIFO_scoreboard;
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
localparam max_fifo_addr = $clog2(FIFO_DEPTH);
logic [FIFO_WIDTH-1:0] data_out_ref;
logic wr_ack_ref , overflow_ref  ,underflow_ref;
logic almostfull_ref , almostempty_ref , full_ref , empty_ref ;
logic [FIFO_WIDTH-1:0] fifo_ref [FIFO_DEPTH-1:0];

reg [max_fifo_addr:0] counter;
bit   [max_fifo_addr-1:0]       w_addr , r_addr;


task  check_data( input FIFO_transaction F_trans);
   reference_model(F_trans);
   if( (F_trans.data_out != data_out_ref) || (F_trans.full!=full_ref) || (F_trans.empty!=empty_ref) ||(F_trans.wr_ack!=wr_ack_ref) || (F_trans.almostfull!=almostfull_ref)||
       (F_trans.almostempty!=almostempty_ref)||(F_trans.overflow!=overflow_ref) || (F_trans.underflow!=underflow_ref) ) begin 
      error_count++;
       $display("error !!");
       print_data(F_trans);
       $display("rd_en=%d , wr_en=%d",F_trans.rd_en,F_trans.wr_en);
       $stop;
   end
   else begin 
     correct_count++;
     print_data(F_trans);
   end
   
endtask 

function void reference_model (input FIFO_transaction F_trans );

  if(!F_trans.rst_n) begin
      w_addr   = 0;
      r_addr   = 0;
      counter  = 0;
      overflow_ref = 1'b0;
      underflow_ref = 1'b0;
      wr_ack_ref = 1'b0;
      data_out_ref = 0;
      almostfull_ref = 0;
      almostempty_ref = 0;
      full_ref = 0;
      empty_ref = 1;
      return;
  end
  if (F_trans.rd_en && (counter != 0)) begin
     data_out_ref = fifo_ref[r_addr];
     r_addr = r_addr + 1; 
  end
  else begin
     if (F_trans.rd_en && empty_ref) begin
        underflow_ref = 1'b1;
     end
     else begin
        underflow_ref = 1'b0;
     end
  end

  if (F_trans.wr_en && (counter < FIFO_DEPTH)) begin
     fifo_ref[w_addr] = F_trans.data_in;
     wr_ack_ref = 1'b1;
     w_addr = w_addr + 1; // wrap by width
  end
  else begin
     wr_ack_ref = 1'b0;
     if (F_trans.wr_en && full_ref)
        overflow_ref = 1'b1;
     else
        overflow_ref = 1'b0;
  end

  if ( ({F_trans.wr_en, F_trans.rd_en} == 2'b10) && !full_ref ) begin
     counter = counter + 1;
  end
  else if ( ({F_trans.wr_en, F_trans.rd_en} == 2'b01) && !empty_ref ) begin
     counter = counter - 1;
  end
  else if ( ({F_trans.wr_en, F_trans.rd_en} == 2'b11) && empty_ref ) begin
     counter = counter + 1;
  end
  else if ( ({F_trans.wr_en, F_trans.rd_en} == 2'b11) && full_ref ) begin
     counter = counter - 1;
  end
  full_ref  = (counter == FIFO_DEPTH)? 1 : 0;
  empty_ref = (counter == 0)? 1 : 0;
  almostfull_ref = (counter == FIFO_DEPTH-1)? 1 : 0; 
  almostempty_ref = (counter == 1)? 1 : 0;
endfunction

task print_data(FIFO_transaction F_trans);
if(F_trans.data_out != data_out_ref) begin 
 $display("error in read data!! design_data_out=%d , reference_data_out=%d",F_trans.data_out,data_out_ref);
end
else begin 
  $display( "read data passed design_data_out=%d , reference_data_out=%d",F_trans.data_out,data_out_ref);
end
if (F_trans.full!=full_ref) begin
 $display("error in full_flag !!design_full=%d , reference_full=%d",F_trans.full,full_ref);
end
else begin 
   $display( "full_flag passed design_full=%d , reference_full=%d",F_trans.full,full_ref);
end

if (F_trans.empty!=empty_ref) begin
 $display("error in empty_flag !! design_empty=%d , reference_empty=%d",F_trans.empty,empty_ref);
end
else begin 
   $display( "empty_flag passed design_empty=%d , reference_empty=%d",F_trans.empty,empty_ref);
end

if (F_trans.wr_ack!=wr_ack_ref) begin
 $display("error in wr_ack_flag !!design_wr_ack=%d , reference_wr_ack=%d",F_trans.wr_ack,wr_ack_ref);
end
else begin 
   $display( "wr_ack_flag passed design_wr_ack=%d , reference_wr_ack=%d",F_trans.wr_ack,wr_ack_ref);
end

if (F_trans.almostfull!=almostfull_ref) begin
 $display("error in almostfull_flag !! design_almostfull=%d , reference_almostfull=%d",F_trans.almostfull,almostfull_ref);
end
else begin 
   $display( "almostfull_flag passed design_almostfull=%d , reference_almostfull=%d",F_trans.almostfull,almostfull_ref);
end

if (F_trans.almostempty!=almostempty_ref) begin
 $display("error in almostempty_flag !!design_almostempty=%d , reference_almostempty=%d",F_trans.almostempty,almostempty_ref);
end
else begin 
   $display( "almostempty_flag passed design_almostempty=%d , reference_almostempty=%d",F_trans.almostempty,almostempty_ref);
end

if (F_trans.overflow!=overflow_ref) begin
 $display("error in overflow_flag !! design_overflow=%d , reference_overflow=%d",F_trans.overflow,overflow_ref);
end
else begin 
   $display( "overflow_flag passed design_overflow=%d , reference_overflow=%d",F_trans.overflow,overflow_ref);
end

if (F_trans.underflow!=underflow_ref) begin
 $display("error in underflow_flag !! design_underflow=%d , reference_underflow=%d",F_trans.underflow,underflow_ref);
end
else begin 
   $display( "underflow_flag passed design_underflow=%d , reference_underflow=%d",F_trans.underflow,underflow_ref);
end
$display("*****************************************************************************************************************************************************");
$display("*****************************************************************************************************************************************************");
endtask 
endclass  
endpackage






