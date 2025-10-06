import FIFO_transaction_pkg::*;
import FIFO_shared_pkg::*;
module FIFO_tb(FIFO_interface.TEST fifo_if);

    FIFO_transaction txn;

    task reset_DUT();
        fifo_if.rst_n = 0;
        fifo_if.wr_en = 0;
        fifo_if.rd_en = 0;
        fifo_if.data_in = '0;
        @(negedge fifo_if.clk);
        fifo_if.rst_n = 1;
        @(negedge fifo_if.clk);
    endtask

    initial begin
        txn = new();
        // Reset sequence
        //FIFO_1
        reset_DUT();
        // Random stimulus

        //FIFO_18
        repeat (10000)begin
            randomization:assert(txn.randomize());
            fifo_if.wr_en = txn.wr_en;
            fifo_if.rd_en = txn.rd_en;
            fifo_if.data_in = txn.data_in;
            fifo_if.rst_n = txn.rst_n;
            txn.data_out = fifo_if.data_out;
            txn.full = fifo_if.full;
            txn.empty = fifo_if.empty;
            txn.almostfull = fifo_if.almostfull;
            txn.almostempty = fifo_if.almostempty;
            txn.wr_ack = fifo_if.wr_ack;
            txn.overflow = fifo_if.overflow;
            txn.underflow = fifo_if.underflow;
            @(negedge fifo_if.clk);
        end
        @(negedge fifo_if.clk);
        test_finished = 1;
    end
endmodule