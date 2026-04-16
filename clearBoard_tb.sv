
// verifies functionality of clearBoard
module clearBoard_tb();
	// testbench signals
  logic clk, en, init;
  logic [10:0] x, y;
  logic resetting;
  // instantiate clearBoard
  clearBoard dut(.*);
  
  // set clock period
  parameter CLOCK_PERIOD = 2;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end
  
  // start testing
  initial begin
    init <= 1; en <= 0; @(posedge clk);
	 init <= 0;          @(posedge clk);
	            en <= 1; @(posedge clk);
					en <= 0; @(posedge clk);
	                     @(posedge ~resetting);
								@(posedge clk);
							
				 
	 $stop;
  end
endmodule // clearBoard_tb
	 