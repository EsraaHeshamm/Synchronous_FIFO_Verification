////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(fifo_interface.DUT FIFO_IF);
	parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
localparam max_fifo_addr = $clog2(FIFO_DEPTH);
reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge FIFO_IF.clk or negedge FIFO_IF.rst_n) begin
	if (!FIFO_IF.rst_n) begin
		wr_ptr <= 0;
		FIFO_IF.overflow <= 0;
		FIFO_IF.wr_ack<=1'b0;
	end
	else if ( FIFO_IF.wr_en && count<FIFO_DEPTH ) begin
		mem[wr_ptr] <= FIFO_IF.data_in;
		FIFO_IF.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		FIFO_IF.wr_ack <= 0; 
		if (FIFO_IF.full && FIFO_IF.wr_en)
			FIFO_IF.overflow <= 1;
		else begin 
			FIFO_IF.overflow <= 0;
	  end
	end
end

always @(posedge FIFO_IF.clk or negedge FIFO_IF.rst_n) begin
	if (!FIFO_IF.rst_n) begin
		FIFO_IF.data_out<=0;
		rd_ptr <= 0;
		FIFO_IF.underflow<=0;
	end
	else if (FIFO_IF.rd_en && count!=0 ) begin
		FIFO_IF.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
	else begin 
		if (FIFO_IF.empty && FIFO_IF.rd_en) 
				FIFO_IF.underflow <= 1;
		else
				FIFO_IF.underflow <= 0;
	end
end

always @(posedge FIFO_IF.clk or negedge FIFO_IF.rst_n) begin
	if (!FIFO_IF.rst_n) begin
		count <= 0;
	end
	else begin
		 if	( ({FIFO_IF.wr_en, FIFO_IF.rd_en} == 2'b10) && !FIFO_IF.full) 
			count <= count + 1;
		else if ( ({FIFO_IF.wr_en, FIFO_IF.rd_en} == 2'b01) && !FIFO_IF.empty) begin
			count <= count - 1;
		end
		else if ( ({FIFO_IF.wr_en, FIFO_IF.rd_en} == 2'b11) && FIFO_IF.empty) begin
			 count <= count + 1;
			end
      else if ( ({FIFO_IF.wr_en, FIFO_IF.rd_en} == 2'b11) && FIFO_IF.full) begin
       			count <= count - 1;
		end
	end
end


assign FIFO_IF.full = (count == FIFO_DEPTH)? 1 : 0;
assign FIFO_IF.empty = (count == 0)? 1 : 0;
assign FIFO_IF.almostfull = (count == FIFO_DEPTH-1)? 1 : 0; 
assign FIFO_IF.almostempty = (count == 1)? 1 : 0;


//internal_assertion
`ifdef SIM
always_comb begin
 if(!FIFO_IF.rst_n) begin 
  assert_rst_out: assert final (FIFO_IF.data_out == 0);
  assert_rst_full: assert final (FIFO_IF.full == 0);
  assert_rst_empty: assert final (FIFO_IF.empty == 1);
  assert_rst_almostfull: assert final (FIFO_IF.almostfull == 0);
  assert_rst_almostempty: assert final (FIFO_IF.almostempty == 0);
  assert_rst_wr_ack: assert final (FIFO_IF.wr_ack == 0);
  assert_rst_overflow: assert final (FIFO_IF.overflow == 0); 
  assert_rst_underflow: assert final (FIFO_IF.underflow == 0); 
  assert_rst_counter: assert  final ( count==0); 

  cover_rst_out: cover final (FIFO_IF.data_out == 0);
  cover_rst_full: cover final (FIFO_IF.full == 0);
  cover_rst_empty: cover final (FIFO_IF.empty == 1);
  cover_rst_almostfull: cover final (FIFO_IF.almostfull == 0);
  cover_rst_almostempty: cover final (FIFO_IF.almostempty == 0);
  cover_rst_wr_ack: cover final (FIFO_IF.wr_ack == 0);
  cover_rst_overflow: cover final (FIFO_IF.overflow == 0); 
  cover_rst_underflow: cover final (FIFO_IF.underflow == 0); 
  cover_rst_counter: cover  final ( count==0); 

 end
end

always_comb begin 

 assert_full: assert final (FIFO_IF.full ==(count==FIFO_DEPTH));
 assert_empty: assert final (FIFO_IF.empty==(count==0));
 assert_almost_full: assert final (FIFO_IF.almostfull==(count==(FIFO_DEPTH-1)));
 assert_almost_empty:assert final (FIFO_IF.almostempty==(count==1));
 cover_full: cover final (FIFO_IF.full ==(count==FIFO_DEPTH));
 cover_empty: cover final (FIFO_IF.empty==(count==0));
 cover_almost_full: cover final (FIFO_IF.almostfull==(count==(FIFO_DEPTH-1)));
 cover_almost_empty:cover final (FIFO_IF.almostempty==(count==1));

end

property wr_ack_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n) ( (FIFO_IF.wr_en) && (count<FIFO_DEPTH) ) |=> FIFO_IF.wr_ack  ;
endproperty

property over_flow_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n)  (FIFO_IF.wr_en && (FIFO_IF.full) )  |=>    FIFO_IF.overflow ;
endproperty

property under_flow_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n) ( FIFO_IF.rd_en && (FIFO_IF.empty) ) |=>  FIFO_IF.underflow ;
endproperty

property rd_ptr_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n) ( rd_ptr ==7 && (FIFO_IF.rd_en) && (!FIFO_IF.empty) ) |=>  (rd_ptr==0); 
endproperty

property wr_ptr_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n) ( (FIFO_IF.wr_en) && (wr_ptr == (FIFO_DEPTH-1)) && (!FIFO_IF.full) ) |=> (wr_ptr==0); 
endproperty

property rd_ptr_range_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n)  rd_ptr<FIFO_DEPTH; 
endproperty

property wr_ptr_range_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n)  wr_ptr<FIFO_DEPTH; 
endproperty

property count_range_p;
@(posedge FIFO_IF.clk) disable iff (!FIFO_IF.rst_n) count <= FIFO_DEPTH; 
endproperty

  assert_wr_ack: assert property (wr_ack_p);
  assert_over_flow: assert property (over_flow_p);
  assert_under_flow: assert property (under_flow_p);
  assert_rd_ptr: assert property (rd_ptr_p);
  assert_wr_ptr: assert property (wr_ptr_p);
  assert_rd_ptr_range: assert property (rd_ptr_range_p);
  assert_wr_ptr_range: assert property (wr_ptr_range_p);
  assert_count_range: assert property (count_range_p);
  cover_wr_ack: cover property (wr_ack_p);
  cover_over_flow: cover property (over_flow_p);
  cover_under_flow_p: cover property (under_flow_p);
  cover_rd_ptr: cover property (rd_ptr_p);
  cover_wr_ptr: cover property (wr_ptr_p);
  cover_rd_ptr_range: cover property (rd_ptr_range_p);
  cover_wr_ptr_range: cover property (wr_ptr_range_p);
  cover_count_range: cover property (count_range_p);
`endif
endmodule






