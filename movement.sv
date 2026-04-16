// Module to handle movement by placing inputs in a fifo buffer
// Input signals:
//  clk: Clock signal that drives synchronization
//  reset: Reset signal
//  left_in: An input to move left
//  right_in: An input to move right
//  rotate_in: An input to rotate
//  next_input: A request to read from the fifo buffer
// Output signals:
//  game_input: 3 bit input signal to be used to determine control logic
module movement (
  input logic clk, reset,
  input logic left_in, right_in, rotate_in, next_input,
  output logic [2:0] game_input
);

  logic down_in;
  logic [24:0] grav;

  // set up and instantiate fifo buffer
  logic empty, full, rd, wr;
  logic [1:0] w_data, r_data;
  fifo #(.DATA_WIDTH(2), .ADDR_WIDTH(2)) buffer (.*);

  logic move;
  assign move = left_in || right_in || rotate_in;
  assign down_in = (grav == 15000000);
  always_ff @(posedge clk) begin
	rd <= !empty && next_input && !down_in;
	// write an input into the fifo buffer
	if (!full && move) begin
	  wr <= 1;
	  if (left_in) begin
		w_data <= 2'b10;
	  end
	  else if (right_in) begin
		w_data <= 2'b01;
	  end
	  else w_data <= 2'b00;
    end
	 else begin
	   wr <= 0;
	 end

	// decides what to send out through game_input
	// down takes priority, then tries to read through buffer
	if (next_input) begin
	  if (down_in) begin
	    game_input <= 3'b011;
	  end
	  else if (empty) begin
	    game_input <= 3'b111;
	  end
	  else game_input <= r_data;
	end

	// gravity counter
	if (reset) begin
	  grav <= 1;
	end
	else if (down_in) begin
	  if (next_input) grav <= 1;
	    else grav <= grav;
	 end
	else grav <= grav + 1;
  end
endmodule
