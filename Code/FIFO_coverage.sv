package FIFO_coverage_pkg;
    import FIFO_transaction_pkg::*;

    class FIFO_coverage;
        FIFO_transaction F_cvg_txn = new();
//-----------------------covergroup-----------------------//
        covergroup FIFO_cvg_cg;
            wr_en_c:coverpoint F_cvg_txn.wr_en {
                bins wr_en_0 = {0};
                bins wr_en_1 = {1};
            }
            rd_en_c:coverpoint F_cvg_txn.rd_en {
                bins rd_en_0 = {0};
                bins rd_en_1 = {1};
            }
            full_c:coverpoint F_cvg_txn.full {
                bins full_0 = {0};
                bins full_1 = {1};
            }
            empty_c:coverpoint F_cvg_txn.empty {
                bins empty_0 = {0};
                bins empty_1 = {1};
            }
            almostfull_c:coverpoint F_cvg_txn.almostfull {
                bins almostfull_0 = {0};
                bins almostfull_1 = {1};
            }
            almostempty_c:coverpoint F_cvg_txn.almostempty {
                bins almostempty_0 = {0};
                bins almostempty_1 = {1};
            }
            wr_ack_c:coverpoint F_cvg_txn.wr_ack {
                bins wr_ack_0 = {0};
                bins wr_ack_1 = {1};
            }
            overflow_c:coverpoint F_cvg_txn.overflow {
                bins overflow_0 = {0};
                bins overflow_1 = {1};
            }
            underflow_c:coverpoint F_cvg_txn.underflow {
                bins underflow_0 = {0};
                bins underflow_1 = {1};
            }
//-----------------------cross coverage-----------------------//
            //FIFO_3 //FIFO_9 //FIFO_11 //FIFO_14
            cross_1: cross wr_en_c, rd_en_c , full_c{
                illegal_bins wr_en_0_rd_en_1_full_1 = binsof(wr_en_c.wr_en_0) && binsof(rd_en_c.rd_en_1) && binsof(full_c.full_1);
                illegal_bins wr_en_1_rd_en_1_full_1 = binsof(wr_en_c.wr_en_1) && binsof(rd_en_c.rd_en_1) && binsof(full_c.full_1);
            }
            //FIFO_2 //FIFO_10 //FIFO_12 //FIFO_13
            cross_2: cross wr_en_c, rd_en_c , empty_c;
            //FIFO_5
            cross_3: cross wr_en_c, rd_en_c , almostfull_c;
            //FIFO_4
            cross_4: cross wr_en_c, rd_en_c , almostempty_c;
            //FIFO_6
            cross_5: cross wr_en_c, rd_en_c , wr_ack_c{
                illegal_bins wr_en_0_rd_en_0_wr_ack_1 = binsof(wr_en_c.wr_en_0) && binsof(rd_en_c.rd_en_0) && binsof(wr_ack_c.wr_ack_1);
                illegal_bins wr_en_0_rd_en_1_wr_ack_1 = binsof(wr_en_c.wr_en_0) && binsof(rd_en_c.rd_en_1) && binsof(wr_ack_c.wr_ack_1);
            }
            //FIFO_7
            cross_6: cross wr_en_c, rd_en_c , overflow_c{
                illegal_bins wr_en_0_rd_en_0_overflow_1 = binsof(wr_en_c.wr_en_0) && binsof(rd_en_c.rd_en_0) && binsof(overflow_c.overflow_1);
                illegal_bins wr_en_0_rd_en_1_overflow_1 = binsof(wr_en_c.wr_en_0) && binsof(rd_en_c.rd_en_1) && binsof(overflow_c.overflow_1);
            }
            //FIFO_8
            cross_7: cross wr_en_c, rd_en_c , underflow_c{
                illegal_bins wr_en_0_rd_en_0_underflow_1 = binsof(wr_en_c.wr_en_0) && binsof(rd_en_c.rd_en_0) && binsof(underflow_c.underflow_1);
                illegal_bins wr_en_1_rd_en_0_underflow_1 = binsof(wr_en_c.wr_en_1) && binsof(rd_en_c.rd_en_0) && binsof(underflow_c.underflow_1);
            }
        endgroup : FIFO_cvg_cg
//-----------------------constructor-----------------------//
        function new();
            FIFO_cvg_cg = new;
        endfunction
//-----------------------Sample-----------------------//
        function void sample_data(FIFO_transaction F_txn);
            FIFO_cvg_cg.sample();
            this.F_cvg_txn = F_txn;
        endfunction
    endclass : FIFO_coverage
endpackage : FIFO_coverage_pkg
