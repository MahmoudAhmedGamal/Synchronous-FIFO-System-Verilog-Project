////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_interface.DUT fifo_if);

localparam max_fifo_addr = $clog2(fifo_if.FIFO_DEPTH);

reg [fifo_if.FIFO_WIDTH-1:0] mem [fifo_if.FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		wr_ptr <= 0;
		fifo_if.overflow <= 0;//added reset for overflow
		fifo_if.wr_ack <= 0;  //added reset for wr_ack
	end
	else if (fifo_if.wr_en && count < fifo_if.FIFO_DEPTH) begin
		mem[wr_ptr] <= fifo_if.data_in;
		fifo_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		fifo_if.wr_ack <= 0; 
		if (fifo_if.full && fifo_if.wr_en)
			fifo_if.overflow <= 1;
		else
			fifo_if.overflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		rd_ptr <= 0;
		fifo_if.underflow <= 0; //added reset for underflow
		fifo_if.data_out <= '0; //added reset for data_out
	end
	else if (fifo_if.rd_en && count != 0) begin
		fifo_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
		fifo_if.underflow <= 0;
	end 
	else begin
		if (fifo_if.empty && fifo_if.rd_en)
			fifo_if.underflow <= 1;
		else
			fifo_if.underflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	    ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b10) && !fifo_if.full) 
			count <= count + 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b01) && !fifo_if.empty)
			count <= count - 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) && fifo_if.full)  //added condition to avoid overflow of count
			count <= count - 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) && fifo_if.empty) //added condition to avoid underflow of count
			count <= count + 1;
	end
end

assign fifo_if.full = (count == fifo_if.FIFO_DEPTH)? 1 : 0;
assign fifo_if.empty = (count == 0)? 1 : 0;
//assign fifo_if.underflow = (fifo_if.empty && fifo_if.rd_en)? 1 : 0;    //underflow should be sequential output not combinational
assign fifo_if.almostfull = (count == fifo_if.FIFO_DEPTH-1)? 1 : 0; //should be FIFO_DEPTH-1 to indicate almost full not FIFO_DEPTH-2
assign fifo_if.almostempty = (count == 1)? 1 : 0;

//-------------------------Assertions-------------------------//
`ifdef SIM 

//-------------------------reset assertions-------------------------//
//FIFO_1
	always_comb begin
		if(!fifo_if.rst_n)begin
			overflow_rst:   assert final (fifo_if.overflow == 0)    else $error("Assertion Failed: Overflow flag not reset,at time     %0t", $time);
			almostfull_rst: assert final (fifo_if.almostfull == 0)  else $error("Assertion Failed: Almost Full flag not reset,at time  %0t", $time);
			almostempty_rst:assert final (fifo_if.almostempty == 0) else $error("Assertion Failed: Almost Empty flag not reset,at time %0t", $time);
			count_rst:      assert final (count == 0)               else $error("Assertion Failed: Count not reset,at time             %0t", $time);
			wr_ptr_rst:     assert final (wr_ptr == 0)              else $error("Assertion Failed: Write Pointer not reset,at time     %0t", $time);
			rd_ptr_rst:     assert final (rd_ptr == 0)              else $error("Assertion Failed: Read Pointer not reset,at time      %0t", $time);
			full_rst:       assert final (fifo_if.full == 0)        else $error("Assertion Failed: Full flag not reset,at time         %0t", $time);
			empty_rst:      assert final (fifo_if.empty == 1)       else $error("Assertion Failed: Empty flag not reset,at time        %0t", $time);
			underflow_rst:  assert final (fifo_if.underflow == 0)   else $error("Assertion Failed: Underflow flag not reset,at time    %0t", $time);
		end
	end

//-------------------------flag assertions-------------------------//
//FIFO_2 //FIFO_3 //FIFO_4 //FIFO_5 
	property empty_flag_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (count == 0)                    |-> (fifo_if.empty == 1'b1);
	endproperty
	property full_flag_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (count == fifo_if.FIFO_DEPTH)   |-> (fifo_if.full == 1'b1);
	endproperty
	property Almost_Full_flag_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (count == fifo_if.FIFO_DEPTH-1) |-> (fifo_if.almostfull == 1'b1);
	endproperty
	property Almost_Empty_flag_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (count == 1)                    |-> (fifo_if.almostempty == 1'b1);
	endproperty
	//FIFO_2
	empty_flag_check_as       :assert property (empty_flag_check)        else $error("Assertion Failed: Empty flag");
	//FIFO_3
	full_flag_check_as        :assert property (full_flag_check)         else $error("Assertion Failed: Full flag");
	//FIFO_4
	Almost_Full_flag_check_as :assert property (Almost_Full_flag_check)  else $error("Assertion Failed: Almost Full flag");
	//FIFO_5
	Almost_Empty_flag_check_as:assert property (Almost_Empty_flag_check) else $error("Assertion Failed: Almost Empty flag");
	cover property (empty_flag_check);
	cover property (full_flag_check);
	cover property (Almost_Full_flag_check);
	cover property (Almost_Empty_flag_check);

//-------------------------sequential assertions-------------------------//
	//FIFO_6 //FIFO_7 //FIFO_8
	property wr_ack_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.wr_en && !fifo_if.full) |=> (fifo_if.wr_ack == 1'b1);
	endproperty
	property overflow_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.wr_en && fifo_if.full)  |=> (fifo_if.overflow == 1'b1);
	endproperty
	property underflow_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.rd_en && fifo_if.empty) |=> (fifo_if.underflow == 1'b1);
	endproperty
	//FIFO_6
	wr_ack_check_as   :assert property (wr_ack_check)    else $error("Assertion Failed: Write Acknowledge");
	//FIFO_7
	overflow_check_as :assert property (overflow_check)  else $error("Assertion Failed: Overflow");
	//FIFO_8
	underflow_check_as:assert property (underflow_check) else $error("Assertion Failed: Underflow");
	cover property (wr_ack_check);
	cover property (overflow_check);
	cover property (underflow_check);

//-------------------------count change assertions-------------------------//
	//FIFO_9 //FIFO_10 //FIFO_11 //FIFO_12
	property wr_only_not_full_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.wr_en && !fifo_if.rd_en && !fifo_if.full)  |=> count == $past(count) + 1'b1;
	endproperty
	property rd_only_not_empty_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (!fifo_if.wr_en && fifo_if.rd_en && !fifo_if.empty) |=> count == $past(count) - 1'b1;
	endproperty
	property wr_rd_full_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.wr_en && fifo_if.rd_en && fifo_if.full)    |=> count == $past(count) - 1'b1;
	endproperty
	property wr_rd_empty_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.wr_en && fifo_if.rd_en && fifo_if.empty)   |=> count == $past(count) + 1'b1;
	endproperty
	//FIFO_9
	wr_only_not_full_check_as :assert property (wr_only_not_full_check)  else $error("Assertion Failed: Write Only when not Full");
	//FIFO_10
	rd_only_not_empty_check_as:assert property (rd_only_not_empty_check) else $error("Assertion Failed: Read Only when not Empty");
	//FIFO_11
	wr_rd_full_check_as       :assert property (wr_rd_full_check)        else $error("Assertion Failed: Write and Read when Full");
	//FIFO_12
	wr_rd_empty_check_as      :assert property (wr_rd_empty_check)       else $error("Assertion Failed: Write and Read when Empty");
	cover property (wr_only_not_full_check);
	cover property (rd_only_not_empty_check);
	cover property (wr_rd_full_check);
	cover property (wr_rd_empty_check);

//-------------------------pointer increment assertions-------------------------//
	//FIFO_13 //FIFO_14 
	property rd_pointer_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.rd_en && !fifo_if.empty) |=> (rd_ptr == $past(rd_ptr) + 1'b1);
	endproperty
	property wr_pointer_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (fifo_if.wr_en && !fifo_if.full)  |=> (wr_ptr == $past(wr_ptr) + 1'b1);
	endproperty
	//FIFO_13
	rd_pointer_check_as:assert property (rd_pointer_check) else $error("Assertion Failed: Read Pointer not incremented at time %0t" , $time);
	//FIFO_14
	wr_pointer_check_as:assert property (wr_pointer_check) else $error("Assertion Failed: Write Pointer not incremented at time %0t", $time);
	cover property (rd_pointer_check);
	cover property (wr_pointer_check);
//-------------------------range assertions-------------------------//
	//FIFO_15 //FIFO_16 //FIFO_17
	property wr_ptr_range_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (wr_ptr < fifo_if.FIFO_DEPTH);
	endproperty
	property rd_ptr_range_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (rd_ptr < fifo_if.FIFO_DEPTH);
	endproperty
	property count_range_check;
		@(posedge fifo_if.clk) disable iff (!fifo_if.rst_n) (count <= fifo_if.FIFO_DEPTH);
	endproperty
	//FIFO_15
	wr_ptr_range_check_as:assert property (wr_ptr_range_check) else $error("Assertion Failed: Write Pointer out of range at time %0t", $time);
	//FIFO_16
	rd_ptr_range_check_as:assert property (rd_ptr_range_check) else $error("Assertion Failed: Read Pointer out of range  at time %0t", $time);
	//FIFO_17
	count_range_check_as :assert property (count_range_check)  else $error("Assertion Failed: Count out of range         at time %0t", $time);
	cover property (wr_ptr_range_check);
	cover property (rd_ptr_range_check);
	cover property (count_range_check);

`endif
endmodule