// this module tests the line drawer
module line_drawer_tb();
	// initialize signals
  logic clk, reset, en;
  logic [10:0]	x0, y0, x1, y1;
  logic done;
  logic [10:0] x, y;
	// initialize the line_drawer
  line_drawer dut (.*);
  // set clock period
  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end
  // begin the test
  initial begin
    en <= 1;
	 // HORIZONTAL
	 reset <= 1; x0 <= 11'd00; y0 <= 11'd00; x1 <= 11'd05; y1 <= 11'd00; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);
	 // VERTICAL
	 reset <= 1; x0 <= 11'd05; y0 <= 11'd05; x1 <= 11'd05; y1 <= 11'd10; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);
	 // RIGHT-DOWN SHALLOW
	 reset <= 1; x0 <= 11'd00; y0 <= 11'd00; x1 <= 11'd10; y1 <= 11'd05; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);
	 // RIGHT-DOWN STEEP
	 reset <= 1; x0 <= 11'd00; y0 <= 11'd00; x1 <= 11'd05; y1 <= 11'd10; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);
	 // RIGHT-UP SHALLOW
	 reset <= 1; x0 <= 11'd00; y0 <= 11'd05; x1 <= 11'd10; y1 <= 11'd00; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
																								@(posedge done);
	 // RIGHT-UP STEEP
	 reset <= 1; x0 <= 11'd00; y0 <= 11'd10; x1 <= 11'd05; y1 <= 11'd00; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);
	 // LEFT-UP SHALLOW												
	 reset <= 1; x0 <= 11'd10; y0 <= 11'd05; x1 <= 11'd00; y1 <= 11'd00; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done); 
	 // LEFT-UP STEEP
	 reset <= 1; x0 <= 11'd05; y0 <= 11'd10; x1 <= 11'd00; y1 <= 11'd00; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);	
	 // LEFT-DOWN SHALLOW
	 reset <= 1; x0 <= 11'd10; y0 <= 11'd00; x1 <= 11'd00; y1 <= 11'd05; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);				
	 // LEFT-DOWN STEEP					
    reset <= 1; x0 <= 11'd05; y0 <= 11'd00; x1 <= 11'd00; y1 <= 11'd10; @(posedge clk);
	 reset <= 0;                                                         @(posedge clk);
	                                                                     @(posedge done);						
																								
	 $stop;
  end
  
endmodule
 