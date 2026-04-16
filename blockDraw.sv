//   Iterates through every pixel coordinate (x,y) in a 640×480 frame
//   to "clear" the screen. When enabled, the module walks through all
//   pixel locations and asserts `resetting` while doing so.
//
// Input Signals:
//   clk: System clock.
//   en: Begin a clearing cycle.
//   init: Asynchronous initialization of state.
//   inputX: the inputted x coordinate we want to draw
//   inputY: the inputted y coordinate we want to draw
//
// Outputs:
//   x, y: Current pixel coordinate being cleared
//   doneBlock: block is done drawing
module blockDraw(
  input logic clk, en, init, input logic [10:0] inputX, inputY,
  output logic [10:0] x, y,
  output logic doneBlock
);

  // states
  enum logic {S_idle = 1'b0, S_clear = 1'b1} ps, ns;
  // resetting is to determine when we are clearing the board


  // next state logic
  // Determines FSM transitions based on enable and coordinates
  always_comb begin
    case(ps)
	 // idle until enable
      S_idle: begin
			if (en) ns = S_clear;
			else ns = S_idle;
      end
		// stay in clear state until whole board cleared
      S_clear: begin
			if (x == inputX+7 && y == inputY+7) begin
				ns = S_idle;
			end
			else ns = S_clear;
      end
    endcase
  end // always_comb
  assign doneBlock = (ps == S_clear && ns == S_idle);

	// State register + coordinate counters
   // On every clock cycle:
   // 	Update state
   // 	If idle, reset coordinates
   // 	If clearing, increment x,y
  always_ff @(posedge clk) begin
  // initialize
	if (init) begin
		ps <= S_idle;
		x <= inputX;
		y <= inputY;
	end
   else begin
      ps <= ns;
		// if in idle, coordinates go to 0,0
      if (ps == S_idle) begin
			x <= inputX;
			y <= inputY;
      end
		// if in clear, and x == 639, set x to 0 and increment y
      if (ps == S_clear) begin
        if (ns != S_idle) begin
          if (x == inputX+7 && ns != S_idle) begin
            x <= inputX;
            y <= y + 1;
          end
		  // if x != 639, increment x
          else x <= x + 1;
        end
      end
    end
  end // always_ff
endmodule // blockDraw

`timescale 1ns/1ps

module blockDraw_tb();

    // ------------------------------------------------------------
    // DUT I/O
    // ------------------------------------------------------------
    logic clk, en, init;
    logic [10:0] inputX, inputY;
    logic [10:0] x, y;
    logic doneBlock;

    // ------------------------------------------------------------
    // Clock Generation
    // ------------------------------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk;   // 100 MHz
    end

    // ------------------------------------------------------------
    // Instantiate DUT
    // ------------------------------------------------------------
    blockDraw dut(
        .clk(clk),
        .en(en),
        .init(init),
        .inputX(inputX),
        .inputY(inputY),
        .x(x),
        .y(y),
        .doneBlock(doneBlock)
    );

    // ------------------------------------------------------------
    // Stimulus
    // ------------------------------------------------------------
    initial begin
        // Initial values
        en   = 0;
        init = 1;
        inputX = 100;
        inputY = 200;

        // Apply init for a short time
        repeat (2) @(posedge clk);
        init = 0;

        $display("==== Starting blockDraw test ====");

        // Wait a bit then enable clearing
        repeat (5) @(posedge clk);
        en = 1;

        // Keep enable high for 1 cycle (FSM only checks en in S_idle)
        @(posedge clk);
        en = 0;

        // Run long enough to finish clearing the 8×8 block
        repeat (200) @(posedge clk);

        $display("==== Test complete ====");
        $stop;
    end


    // ------------------------------------------------------------
    // Monitor Output
    // ------------------------------------------------------------
    initial begin
        $display("  time | ps ns |   x    y   | doneBlock");
        $display("--------------------------------------------");

        forever begin
            @(posedge clk);
            $display("%6t |  %0d   %0d | %4d  %4d |     %b",
                     $time,
                     dut.ps, dut.ns,
                     x, y,
                     doneBlock);
        end
    end

endmodule
