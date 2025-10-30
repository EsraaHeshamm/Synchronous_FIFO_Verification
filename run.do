vlib work
vlog *.*v +cover -covercells +define+SIM
vsim -voptargs=+acc work.fifo_top -cover
add wave *
add wave -position insertpoint  \
sim:/fifo_top/FIFO_IF/rst_n \
sim:/fifo_top/FIFO_IF/wr_en\
sim:/fifo_top/FIFO_IF/data_in \
sim:/fifo_top/FIFO_IF/wr_ack \
sim:/fifo_top/FIFO_IF/almostfull \
sim:/fifo_top/FIFO_IF/full \
sim:/fifo_top/FIFO_IF/overflow \
sim:/fifo_top/FIFO_IF/rd_en \
sim:/fifo_top/FIFO_IF/almostempty \
sim:/fifo_top/FIFO_IF/empty \
sim:/fifo_top/FIFO_IF/underflow \
sim:/fifo_top/FIFO_IF/data_out 
add wave -position insertpoint sim:/fifo_top/dut/*
add wave -position insertpoint  \sim:/fifo_top/dut/mem
add wave -position insertpoint  \
sim:/shared_pkg::correct_count \
sim:/shared_pkg::error_count \
sim:/shared_pkg::test_finished
add wave /fifo_top/dut/assert_rst_out /fifo_top/dut/assert_rst_full /fifo_top/dut/assert_rst_empty /fifo_top/dut/assert_rst_almostfull /fifo_top/dut/assert_rst_almostempty /fifo_top/dut/assert_rst_wr_ack /fifo_top/dut/assert_rst_overflow /fifo_top/dut/assert_rst_underflow /fifo_top/dut/assert_rst_counter /fifo_top/dut/assert_full /fifo_top/dut/assert_empty /fifo_top/dut/assert_almost_full /fifo_top/dut/assert_almost_empty /fifo_top/dut/assert_wr_ack /fifo_top/dut/assert_over_flow /fifo_top/dut/assert_under_flow /fifo_top/dut/assert_rd_ptr /fifo_top/dut/assert_wr_ptr /fifo_top/dut/assert_rd_ptr_range /fifo_top/dut/assert_wr_ptr_range /fifo_top/dut/assert_count_range
coverage save fifo_top.ucdb -du work.FIFO -onexit
run -all


