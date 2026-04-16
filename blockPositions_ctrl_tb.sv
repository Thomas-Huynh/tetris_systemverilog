module blockPositions_ctrl_tb();

  logic clk, reset, start;
  logic [2:0] game_input;
  
  logic coll_up, coll_down, coll_left, coll_right, can_rotate;
  logic has_line;
  logic load_init, load_block;
  logic move_left, move_right, rotate, move_down;
  logic lock_board, shift_board, done_shift;
  logic board_ready, begin_draw;
  logic next_input, done;
  
  blockPositions_ctrl dut(.*);
  
  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end
  
  
  initial begin
    reset <= 1; 
	 board_ready <= 1;
	 start <= 0; 
	 game_input <= 3'b111;
	 coll_up <= 0; 
	 coll_down <= 0; 
	 coll_left <= 0; 
	 coll_right <= 0; 
	 can_rotate <= 1; 
	 done_shift <= 0;
	 @(posedge clk);
	 
	 reset <= 0; @(posedge clk);
	 start <= 1; @(posedge clk);
	 start <= 0; @(posedge clk);
	 
	 repeat(20) @(posedge clk);
	 
	 game_input <= 3'b010; repeat(4) @(posedge clk);
	 coll_left <= 1;       @(posedge clk);
	                       repeat(2) @(posedge clk);
	 game_input <= 3'b111; @(posedge clk);
	 coll_left <= 0; 
	 @(posedge clk);
	 
	 game_input <= 3'b001; repeat(4) @(posedge clk);
    coll_right <= 1;      @(posedge clk);
	                       repeat(2) @(posedge clk);
	 game_input <= 3'b111;
	 coll_right <= 0; 
	 @(posedge clk);
	 
	 game_input <= 3'b000; repeat(4) @(posedge clk);
	 can_rotate <= 0;      @(posedge clk);
	                       repeat(2) @(posedge clk);
	 game_input <= 3'b111;
	 can_rotate <= 1;
	 @(posedge clk);
	 
	 game_input <= 3'b011;
	 repeat(4) @(posedge clk);
	 
	 coll_down <= 1;
	 repeat(4) @(posedge clk);
	 
	 done_shift <= 1;
	 repeat(5) @(posedge clk);
	 
	 game_input <= 3'b111;
	 coll_down <= 0;
	 @(posedge clk);
	 
	 coll_up <= 1;
	 repeat(10) @(posedge clk);
	 
	 $stop;
  end 
endmodule
	 
	 