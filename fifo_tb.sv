import shared_pkg::*;
import trans_pkg::*;
import scoreboard_pkg::*;
module fifo_tb ( fifo_interface.TEST FIFO_IF );
FIFO_transaction trans_tb=new();
initial begin
  $readmemh("mem.dat", fifo_top.dut.mem);
end

initial begin 
test_finished=0;
assert_rst();
trans_tb.constraint_mode(0);
trans_tb.write_only.constraint_mode(1);
for(int i=0 ; i<10;i++) begin 
assert(trans_tb.randomize());
@(negedge FIFO_IF.clk);
FIFO_IF.rst_n=trans_tb.rst_n;
FIFO_IF.data_in=trans_tb.data_in;
FIFO_IF.wr_en=trans_tb.wr_en;
FIFO_IF.rd_en=trans_tb.rd_en;
end

trans_tb.write_only.constraint_mode(0);
trans_tb.read_only.constraint_mode(1);
trans_tb.data_in.rand_mode(0);
for(int i=0 ; i<10;i++) begin 
assert(trans_tb.randomize());
@(negedge FIFO_IF.clk);
FIFO_IF.rst_n=trans_tb.rst_n;
FIFO_IF.data_in=trans_tb.data_in;
FIFO_IF.wr_en=trans_tb.wr_en;
FIFO_IF.rd_en=trans_tb.rd_en;
end

trans_tb.constraint_mode(1);
trans_tb.write_only.constraint_mode(0);
trans_tb.read_only.constraint_mode(0);
trans_tb.data_in.rand_mode(1);
for(int i=0 ; i<1000;i++) begin 
assert(trans_tb.randomize());
@(negedge FIFO_IF.clk);
FIFO_IF.rst_n=trans_tb.rst_n;
FIFO_IF.data_in=trans_tb.data_in;
FIFO_IF.wr_en=trans_tb.wr_en;
FIFO_IF.rd_en=trans_tb.rd_en;
end
test_finished=1;
end

task assert_rst();
trans_tb.rst_n=0;
trans_tb.wr_en=1;
trans_tb.data_in=0;
trans_tb.rd_en=1;
@(negedge FIFO_IF.clk);
FIFO_IF.rst_n=trans_tb.rst_n;
FIFO_IF.data_in=trans_tb.data_in;
FIFO_IF.wr_en=trans_tb.wr_en;
FIFO_IF.rd_en=trans_tb.rd_en;
endtask
endmodule



