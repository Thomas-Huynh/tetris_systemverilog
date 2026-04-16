// module to test the validity of the line_drawer_ctrl_tb
module line_drawer_ctrl_tb();
	// testbench signals
  logic clk, reset, en;
  logic done;
  logic is_steep, x1_gt_x0, y1_gt_y0;
  logic x_gt_x1, err_geq_0;
  logic Load_points, swap_xy, swap_order;
  logic Load_meta, Load_ypos, Load_yneg, Load_err;
  logic out_reverse, out;
  logic incr, handle_err;
  // instantiate the line_drawer_ctrl to test
  line_drawer_ctrl dut (.*);
  
  // set clock period
  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end
  // start the test
  initial begin
    reset <= 1; en <= 1; is_steep <= 1; x1_gt_x0 <= 1; y1_gt_y0 <= 1; x_gt_x1 <= 0; err_geq_0 <= 1; @(posedge clk);
	 reset <= 0;                                                                                     @(posedge clk);
	                                                                                                 repeat(10) @(posedge clk);
	                                                                   x_gt_x1 <= 1;                 @(posedge clk);
																														          @(posedge done);
	 reset <= 1;          is_steep <= 0; x1_gt_x0 <= 0; y1_gt_y0 <= 0; x_gt_x1 <= 0; err_geq_0 <= 0; @(posedge clk);
    reset <= 0;                                                                                     @(posedge clk);
                                                                                                    repeat(10) @(posedge clk);
																			             x_gt_x1 <= 1;                 @(posedge clk);
																														          @(posedge done);
	 reset <= 1; en <= 0;                                                                            @(posedge clk);
	 reset <= 0;                                                                                     @(posedge clk);
	                                                                                                 repeat(2) @(posedge clk);
    $stop; 
  end

endmodule // line_drawer_ctrl_tb

