/*
  Module: line_drawer_datapath_tb
  
  Description:
    Testbench for the line_drawer_datapath module. Tests the datapath by
    loading endpoint coordinates and sequencing through control signals to
    verify the line drawing algorithm's datapath operations.
 
  Connections:
    Instantiates line_drawer_datapath (dut) with all signals connected
    via implicit port connections (.*)
 */
 
module line_drawer_datapath_tb();
	// signals
  logic clk;
  logic [10:0] x0, y0, x1, y1;
  logic [10:0] x, y;
  
  logic Load_points, swap_xy, swap_order;
  logic Load_meta, Load_ypos, Load_yneg, Load_err;
  logic out_reverse, out;
  logic incr, handle_err;
  logic is_steep, x1_gt_x0, y1_gt_y0;
  logic x_gt_x1, err_geq_0;
  
  // instantiate the module
  line_drawer_datapath dut (.*);
  // more signals and also assigns
  logic [10:0] signals;
  assign Load_points = signals[10];
  assign swap_xy = signals[9];
  assign swap_order = signals[8];
  assign Load_meta = signals[7];
  assign Load_ypos = signals[6];
  assign Load_yneg = signals[5];
  assign Load_err = signals[4];
  assign out_reverse = signals[3];
  assign out = signals[2];
  assign incr = signals[1];
  assign handle_err = signals[0];
  // set clock period
  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
	 forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end
  
  // begin test
  initial begin
    x0 <= 5; y0 <= 10; x1 <= 1; y1 <= 2; signals <= 11'b10000000000; @(posedge clk);
	 for (int i = 0; i < 11; i++) begin
	   signals <= signals >> 1;
		@(posedge clk);
	 end
	 
	 $stop;
  end
endmodule // line_drawer_datapath_tb
