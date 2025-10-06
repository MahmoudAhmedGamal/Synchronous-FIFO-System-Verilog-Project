
interface FIFO_interface (clk);

parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
input bit clk;
logic [FIFO_WIDTH-1:0] data_in;
logic rst_n, wr_en, rd_en;
logic [FIFO_WIDTH-1:0] data_out;
logic wr_ack, overflow;
logic full, empty, almostfull, almostempty, underflow;

modport DUT (input clk, rst_n, wr_en, rd_en, data_in,
             output full, empty, almostfull, almostempty, wr_ack, overflow, underflow, data_out);

modport TEST (input clk, full, empty, almostfull, almostempty, wr_ack, overflow, underflow,data_out,
              output rst_n, wr_en, rd_en, data_in );

modport MON (input clk, rst_n, wr_en, rd_en, data_in, data_out,full, empty, almostfull, almostempty, wr_ack, overflow, underflow);
endinterface

 