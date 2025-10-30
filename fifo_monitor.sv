 import shared_pkg::*;
 import scoreboard_pkg::*;
 import trans_pkg::*;
 import coverage_pkg::*;
module fifo_monitor (fifo_interface.MONITOR FIFO_IF);
 FIFO_coverage    fifo_cover=new();
 FIFO_transaction fifo_trans=new();
 FIFO_scoreboard  fifo_scoerboard=new();
 
 initial begin 

  forever begin 
   @(negedge FIFO_IF.clk);
   fifo_trans.data_in=FIFO_IF.data_in;
   fifo_trans.wr_en=FIFO_IF.wr_en;
   fifo_trans.rd_en=FIFO_IF.rd_en;
   fifo_trans.rst_n=FIFO_IF.rst_n;
   fifo_trans.data_out=FIFO_IF.data_out;
   fifo_trans.full=FIFO_IF.full;
   fifo_trans.empty=FIFO_IF.empty;
   fifo_trans.almostfull=FIFO_IF.almostfull;
   fifo_trans.almostempty=FIFO_IF.almostempty;
   fifo_trans.overflow=FIFO_IF.overflow;
   fifo_trans.underflow=FIFO_IF.underflow;
   fifo_trans.wr_ack=FIFO_IF.wr_ack;
    fork

     begin 
      fifo_cover.sample_data(fifo_trans);
     end

     begin 
      @(posedge FIFO_IF.clk);  
      fifo_scoerboard.check_data(fifo_trans);
     end

    join
    
   if(test_finished) begin 
   	$display("correct_count=%0d, Error_count=%d",correct_count,error_count);
   	$stop;
   end
  end
 end
 endmodule