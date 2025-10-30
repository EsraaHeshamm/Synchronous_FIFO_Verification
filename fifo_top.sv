module fifo_top();

bit clk;

initial begin 

forever
#1 clk=~clk;

end


fifo_interface FIFO_IF(clk);
FIFO           dut    (FIFO_IF);
fifo_tb        tb   (FIFO_IF);
fifo_monitor   mon    (FIFO_IF);



always_comb begin
 if(!FIFO_IF.rst_n) begin 
  assert_rst_out_top: assert final (FIFO_IF.data_out == 0);
  assert_rst_full_top: assert final (FIFO_IF.full == 0);
  assert_rst_empty_top: assert final (FIFO_IF.empty == 1);
  assert_rst_almostfull_top: assert final (FIFO_IF.almostfull == 0);
  assert_rst_almostempty_top: assert final (FIFO_IF.almostempty == 0);
  assert_rst_wr_ack_top: assert final (FIFO_IF.wr_ack == 0);
  assert_rst_overflow_top: assert final (FIFO_IF.overflow == 0); 
  assert_rst_underflow_top: assert final (FIFO_IF.underflow == 0); 
  assert_rst_counter_top: assert  final ( dut.count==0); 

  cover_rst_out_top: cover final (FIFO_IF.data_out == 0);
  cover_rst_full_top: cover final (FIFO_IF.full == 0);
  cover_rst_empty_top: cover final (FIFO_IF.empty == 1);
  cover_rst_almostfull_top: cover final (FIFO_IF.almostfull == 0);
  cover_rst_almostempty_top: cover final (FIFO_IF.almostempty == 0);
  cover_rst_wr_ack_top: cover final (FIFO_IF.wr_ack == 0);
  cover_rst_overflow_top: cover final (FIFO_IF.overflow == 0); 
  cover_rst_underflow_top: cover final (FIFO_IF.underflow == 0); 
  cover_rst_counter_top: cover  final ( dut.count==0); 
 end
end

endmodule

