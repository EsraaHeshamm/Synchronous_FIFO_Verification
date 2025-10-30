package trans_pkg;
class FIFO_transaction;
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
bit clk;
rand logic  [FIFO_WIDTH-1:0] data_in;
rand logic  rst_n, wr_en, rd_en;
logic [FIFO_WIDTH-1:0] data_out;
logic wr_ack, overflow  ,underflow;
logic almostfull, almostempty,full, empty;
integer  RD_EN_ON_DIST , WR_EN_ON_DIST ;


function new (  integer RD_EN_ON_DIST=30 , integer WR_EN_ON_DIST=70);
	this.RD_EN_ON_DIST=RD_EN_ON_DIST;
	this.WR_EN_ON_DIST=WR_EN_ON_DIST;

endfunction  



constraint rst_dist { rst_n dist {  0:=5 , 1:=95  }; }

constraint write_dist { wr_en dist { 0:=(100-WR_EN_ON_DIST) , 1:= WR_EN_ON_DIST }; }

constraint read_dist { rd_en dist { 0:=(100-RD_EN_ON_DIST) , 1:= RD_EN_ON_DIST }; }

constraint write_only {wr_en == 1; rd_en == 0; rst_n == 1;}


constraint read_only {wr_en == 0; rd_en == 1; rst_n == 1;}

endclass 

endpackage


