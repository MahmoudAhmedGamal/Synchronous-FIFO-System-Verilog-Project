import FIFO_transaction_pkg::*;
import FIFO_scoreboard_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_shared_pkg::*;

module FIFO_monitor(FIFO_interface.MON fifo_if);

    FIFO_transaction F_mon_txn;
    FIFO_coverage F_mon_cvg;
    FIFO_scoreboard F_mon_sb;

    initial begin
        F_mon_txn = new();
        F_mon_cvg = new();
        F_mon_sb  = new();
        forever begin
            @(negedge fifo_if.clk);

            F_mon_txn.wr_en      = fifo_if.wr_en;
            F_mon_txn.rd_en      = fifo_if.rd_en;
            F_mon_txn.full       = fifo_if.full;
            F_mon_txn.empty      = fifo_if.empty;
            F_mon_txn.almostfull = fifo_if.almostfull;
            F_mon_txn.almostempty= fifo_if.almostempty;
            F_mon_txn.wr_ack     = fifo_if.wr_ack;
            F_mon_txn.overflow   = fifo_if.overflow;
            F_mon_txn.underflow  = fifo_if.underflow;
            F_mon_txn.data_in    = fifo_if.data_in;
            F_mon_txn.data_out   = fifo_if.data_out;
            F_mon_txn.clk        = fifo_if.clk;
            F_mon_txn.rst_n      = fifo_if.rst_n;

            fork
                begin
                    F_mon_cvg.sample_data(F_mon_txn);
                end
                begin
                    F_mon_sb.check_data(F_mon_txn);
                end
            join
            if (test_finished) begin
                $display("Monitor: Test Finished with %0d errors and %0d correct transactions", error_count, correct_count);
                $stop;
            end
        end
    end
endmodule : FIFO_monitor