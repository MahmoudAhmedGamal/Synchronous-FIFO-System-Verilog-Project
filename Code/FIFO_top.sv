module FIFO_top();
    bit clk;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    FIFO_interface fifo_if(clk);
    FIFO DUT(fifo_if);
    FIFO_tb TEST(fifo_if);
    FIFO_monitor MON(fifo_if);
endmodule : FIFO_top