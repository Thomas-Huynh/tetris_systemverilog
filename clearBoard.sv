//   Iterates through every pixel coordinate (x,y) in a 640×480 frame
//   to "clear" the screen. When enabled, the module walks through all
//   pixel locations and asserts `resetting` while doing so.
//
// Inputs:
//   clk  – System clock.
//   en   – Begin a clearing cycle.
//   init – Asynchronous initialization of state.
//
// Outputs:
//   x, y      – Current pixel coordinate being cleared.
//   resetting – High while the clear operation is active.
module clearBoard (
  input logic clk, en, init,
  output logic [10:0] x, y,
  output logic resetting
);

  // states
  enum logic {S_idle = 1'b0, S_clear = 1'b1} ps, ns;
  // resetting is to determine when we are clearing the board
  assign resetting = (ps == S_clear) || (ps == S_idle && en);
  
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
        if (x == 639 && y == 479) ns = S_idle;
        else ns = S_clear;
      end
    endcase
  end // always_comb

	// State register + coordinate counters
   // On every clock cycle:
   // 	Update state
   // 	If idle, reset coordinates
   // 	If clearing, increment x,y
  always_ff @(posedge clk) begin
  // initialize
    if (init) ps <= S_idle;
    else begin
      ps <= ns;
		// if in idle, coordinates go to 0,0
      if (ps == S_idle) begin
        x <= 0;
        y <= 0;
      end
		// if in clear, and x == 639, set x to 0 and increment y
      if (ps == S_clear) begin 
        if (x == 639) begin
          x <= 0;
          y <= y + 1;
        end
		  // if x != 639, increment x
        else x <= x + 1;
      end
    end
  end // always_ff
endmodule // clearBoard
	   
	   