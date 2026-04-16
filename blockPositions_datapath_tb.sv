`timescale 1 ps / 1 ps

module blockPositions_datapath_tb();

  logic clk, reset;
  logic [19:0][9:0] board_out;

  logic load_init, load_block;
  logic move_left, move_right, rotate, move_down;
  logic lock_board, shift_board;
  logic coll_up, coll_down, coll_left, coll_right, can_rotate;
  logic done_shift;

  blockPositions_datapath dut(.*);

  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end


  initial begin
    reset <= 1; load_init <= 0; load_block <= 0; move_left <= 0; move_right <= 0; rotate <= 0; move_down <= 0; lock_board <= 0; shift_board <= 0; @(posedge clk);
	  reset <= 0;                                                                                                                                  @(posedge clk);
	              load_init <= 1;                                                                                                                  @(posedge clk);
					      load_init <= 0; load_block <= 1;                                                                                             @(posedge clk);
					                      load_block <= 0; move_left <= 1;                                                                             repeat(5) @(posedge clk);
                                                 move_left <= 0; move_right <= 1;                                                                 repeat(10) @(posedge clk);
                                                 move_left <= 1; move_right <= 0;                                                                 repeat(5) @(posedge clk);
                                                 move_left <= 0;                  rotate <= 1;                                                    repeat(4) @(posedge clk);
                                                                                  rotate <= 0; move_down <= 1;                                    repeat(20) @(posedge clk);
                                                                                               move_down <= 0; lock_board <= 1;                   @(posedge clk);
                                                                                                               lock_board <= 0; shift_board <= 1; @(posedge clk);
                                                                                                                                shift_board <= 0; @(posedge done_shift);
    $stop;
  end
endmodule
