module movement_tb();

  logic clk, reset;
  logic left_in, right_in, rotate_in, next_input;
  logic [2:0] game_input;

  movement dut (.*);

  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end


  initial begin
    reset <= 1; left_in <= 0; right_in <= 0; rotate_in <= 0; next_input <= 0; @(posedge clk);
	reset <= 0;                                                               @(posedge clk);
	                                                         next_input <= 1; @(posedge clk);
																				                  repeat(5) @(posedge clk);
														     next_input <= 0; @(posedge clk);
				left_in <= 1;                                                 @(posedge clk);
				left_in <= 0; right_in <= 1;                                  @(posedge clk);
					          right_in <= 0; rotate_in <= 1;                  @(posedge clk);
				left_in <= 1;                rotate_in <= 0;                  @(posedge clk);
					                                                          repeat(3) @(posedge clk);
			    left_in <= 0;                                next_input <= 1; @(posedge clk);
					                                                          repeat(10) @(posedge clk);
	 $stop;
  end

endmodule
