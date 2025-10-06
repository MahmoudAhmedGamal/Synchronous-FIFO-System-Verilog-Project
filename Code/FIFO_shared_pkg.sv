package FIFO_shared_pkg;
    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8;
    int error_count = 0, correct_count = 0;
    bit test_finished = 0;
endpackage : FIFO_shared_pkg