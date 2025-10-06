vlib work
vlog -f src_files.list +cover -covercells +define+SIM 
vsim -voptargs=+acc work.FIFO_top  -cover -classdebug -uvmcontrol=all
run 0
add wave -position insertpoint sim:/FIFO_top/fifo_if/*
add wave -position insertpoint  \sim:/FIFO_top/DUT/wr_ptr \sim:/FIFO_top/DUT/rd_ptr \sim:/FIFO_top/DUT/count  \sim:/FIFO_top/DUT/mem 
add wave -position insertpoint sim:/FIFO_top/DUT/*
add wave /FIFO_top/DUT/overflow_rst /FIFO_top/DUT/almostfull_rst /FIFO_top/DUT/almostempty_rst /FIFO_top/DUT/count_rst /FIFO_top/DUT/wr_ptr_rst /FIFO_top/DUT/rd_ptr_rst /FIFO_top/DUT/full_rst /FIFO_top/DUT/empty_rst /FIFO_top/DUT/underflow_rst /FIFO_top/DUT/empty_flag_check_as /FIFO_top/DUT/full_flag_check_as /FIFO_top/DUT/Almost_Full_flag_check_as /FIFO_top/DUT/Almost_Empty_flag_check_as /FIFO_top/DUT/wr_ptr_range_check_as /FIFO_top/DUT/rd_ptr_range_check_as /FIFO_top/DUT/count_range_check_as /FIFO_top/DUT/wr_ack_check_as /FIFO_top/DUT/overflow_check_as /FIFO_top/DUT/underflow_check_as /FIFO_top/DUT/wr_only_not_full_check_as /FIFO_top/DUT/rd_only_not_empty_check_as /FIFO_top/DUT/wr_rd_full_check_as /FIFO_top/DUT/wr_rd_empty_check_as /FIFO_top/DUT/rd_pointer_check_as /FIFO_top/DUT/wr_pointer_check_as /FIFO_top/TEST/randomization 
add wave -position insertpoint  \sim:/FIFO_top/MON/F_mon_sb
coverage save FIFO.ucdb -onexit 
run -all
quit -sim
vcover report FIFO.ucdb -details -annotate -all -output FIFO_coverage_report.txt
