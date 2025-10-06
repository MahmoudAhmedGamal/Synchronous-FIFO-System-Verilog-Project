package FIFO_scoreboard_pkg;
    import FIFO_transaction_pkg::*;
    import FIFO_shared_pkg::*;
    class FIFO_scoreboard;
        bit [FIFO_WIDTH-1:0] data_out_ref;
        bit wr_ack_ref, overflow_ref;
        bit full_ref, empty_ref, almostfull_ref, almostempty_ref, underflow_ref;
        bit [FIFO_WIDTH-1:0] fifo_ref[$];
        //FIFO_18
        function void check_data(FIFO_transaction txn);
            reference_model(txn);
            if ( (txn.data_out !== data_out_ref)       && (txn.wr_ack !== wr_ack_ref)         &&        
                 (txn.empty !== empty_ref)             && (txn.full != full_ref)              &&      
                 (txn.almostempty !== almostempty_ref) && (txn.almostfull !== almostfull_ref) && 
                 (txn.underflow !== underflow_ref)     && (txn.overflow !== overflow_ref) ) begin
                $display("ERROR: Mismatch data_out. Expected: %0h, Got: %0h ", data_out_ref, txn.data_out);
                error_count++;
            end
            else begin
                $display("INFO: Data_out matches. Value: %0h", txn.data_out);
                correct_count++;
            end
            $display("INFO: FIFO Status - Full: %0h, Empty: %0h, Almost Full: %0h, Almost Empty: %0h, Underflow: %0h, Overflow: %0h", full_ref, empty_ref, almostfull_ref, almostempty_ref, underflow_ref, overflow_ref);
            $display("INFO: FIFO Write Acknowledge: %0h", wr_ack_ref);
            $display("--------------------------------------------------------------");
        endfunction
        function void reference_model(FIFO_transaction txn);
            // Reset condition
            if (!txn.rst_n) begin
                fifo_ref.delete();
                data_out_ref = '0;
                wr_ack_ref = 0;
                overflow_ref = 0;
                underflow_ref = 0;
                full_ref = 0;
                empty_ref = 1;
                almostfull_ref = 0;
                almostempty_ref = 0;
            end
            else begin
                // Write operation
                if (txn.wr_en && !full_ref) begin
                    fifo_ref.push_back(txn.data_in);
                    wr_ack_ref = 1;
                    overflow_ref = 0;
                end
                else if (txn.wr_en && full_ref) begin
                    wr_ack_ref = 0;
                    overflow_ref = 1;
                end
                else begin
                    wr_ack_ref = 0;
                    overflow_ref = 0;
                end

                // Read operation
                if (txn.rd_en && !empty_ref) begin
                    data_out_ref = fifo_ref.pop_front();
                    underflow_ref = 0;
                end
                else if (txn.rd_en && empty_ref) begin
                    data_out_ref = '0; // No valid data to read
                    underflow_ref = 1;
                end
                else begin
                    data_out_ref = '0; // No read operation
                    underflow_ref = 0;
                end

                // Update status flags
                full_ref = (fifo_ref.size() == FIFO_DEPTH);
                empty_ref = (fifo_ref.size() == 0);
                almostfull_ref = (fifo_ref.size() == FIFO_DEPTH - 1);
                almostempty_ref = (fifo_ref.size() == 1);
            end
        endfunction

    endclass : FIFO_scoreboard
endpackage : FIFO_scoreboard_pkg