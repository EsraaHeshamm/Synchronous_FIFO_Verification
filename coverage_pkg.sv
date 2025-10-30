package coverage_pkg;
import trans_pkg::*;
class FIFO_coverage ;
FIFO_transaction  F_cvg_txn = new();

covergroup covcode ();   	
write_cover: coverpoint F_cvg_txn.wr_en
 {
  
  bins wr_en_0={0};
  bins wr_en_1={1};

 }

read_cover: coverpoint F_cvg_txn.rd_en
 {
  
  bins rd_en_0={0};
  bins rd_en_1={1};

 }

 overflow_cover: coverpoint F_cvg_txn.overflow
 {

  bins overflow_0={0};
  bins overflow_1={1};

 }

 underflow_cover: coverpoint F_cvg_txn.underflow
 {

  bins underflow_0={0};
  bins underflow_1={1};

 }

almostfull_cover: coverpoint F_cvg_txn.almostfull
 {

  bins almostfull_0={0};
  bins almostfull_1={1};

 }

 almostempty_cover: coverpoint F_cvg_txn.almostempty
 {

  bins almostempty_0={0};
  bins almostempty_1={1};

 }

full_cover: coverpoint F_cvg_txn.full
 {

  bins full_0={0};
  bins full_1={1};

 }

empty_cover: coverpoint F_cvg_txn.empty
 {

  bins empty_0={0};
  bins empty_1={1};

 }

wr_ack_cover: coverpoint F_cvg_txn.wr_ack
{

 bins wr_ack_0={0};
 bins wr_ack_1={1};

}

write_read_flags:cross write_cover,read_cover;
write_overflow_cover: cross write_cover , overflow_cover
{
  ignore_bins wr_en_0_overflow_1 = binsof(write_cover.wr_en_0) && binsof(overflow_cover.overflow_1);
}
write_full_cover:cross write_cover ,full_cover;
write_wr_ack_cover: cross write_cover ,wr_ack_cover
{
  ignore_bins wr_en_0_wr_ack_1 = binsof(write_cover.wr_en_0) && binsof(wr_ack_cover.wr_ack_1);
}
write_almostfull_cover:cross write_cover , almostfull_cover;
read_underflow_cover: cross read_cover, underflow_cover
{
  ignore_bins wr_en_0_wr_ack_1 = binsof(read_cover.rd_en_0) && binsof(underflow_cover.underflow_1);
}
read_almostempty_cover:cross read_cover, almostempty_cover;
read_empty_cover: cross read_cover,empty_cover;

endgroup 

function new ();
	covcode =new();
endfunction  

function void sample_data ( input FIFO_transaction  F_txn );
F_cvg_txn=F_txn;
covcode.sample();
endfunction 
endclass 
endpackage



