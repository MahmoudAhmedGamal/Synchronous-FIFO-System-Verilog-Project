package FIFO_transaction_pkg;
    import FIFO_shared_pkg::*;
    class FIFO_transaction;
        bit clk;
        rand bit [FIFO_WIDTH-1:0] data_in;
        rand bit rst_n, wr_en, rd_en;
        bit [FIFO_WIDTH-1:0] data_out;
        bit wr_ack, overflow;
        bit full, empty, almostfull, almostempty, underflow;
        int RD_EN_ON_DIST;
        int WR_EN_ON_DIST;
            function new(int RD_EN_ON_DIST = 30, int WR_EN_ON_DIST = 70);
                this.RD_EN_ON_DIST = RD_EN_ON_DIST; 
                this.WR_EN_ON_DIST = WR_EN_ON_DIST; 
            endfunction
        //FIFO_1
        constraint reset_c { rst_n dist {0:=2 ,1:=98}; }
        //FIFO_6 //FIFO_7 //FIFO_9 //FIFO_10 //FIFO_11 //FIFO_12 //FIFO_14
        constraint wr_en_c { wr_en dist {0:=100-WR_EN_ON_DIST ,1:=WR_EN_ON_DIST}; }
        //FIFO_8 //FIFO_9 //FIFO_10 //FIFO_11 //FIFO_12 //FIFO_13
        constraint rd_en_c { rd_en dist {0:=100-RD_EN_ON_DIST ,1:=RD_EN_ON_DIST}; }
    endclass : FIFO_transaction
endpackage : FIFO_transaction_pkg

