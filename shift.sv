// Module to check if the board needs to be shifted/shift if necessary
// Input signals:
//  clk: Clock used to drive synchronization
//  reset: Reset signal
//  start_shift: Signal to start the checking process
// Output signals:
//  done: Done checking/shifting
//  board_shift: The new, updated version of the board (assign board_internal to it when shift is finished)
module shift(
  input logic clk, reset,
  input logic start_shift,
  input logic [19:0][9:0] board_init,
  output logic done,
  output logic [19:0][9:0] board_shift
);

  enum logic [1:0] {S_ready = 2'b00, S_check = 2'b01, S_shift = 2'b10, S_done = 2'b11} ps, ns;

  // k is which row we are currently on
  logic [4:0] k;
  logic has_line;

  assign has_line = (board_shift[k] == 10'b1111111111);
  assign done = (ps == S_done);

  // combinational logic to determine next state
  always_comb begin
    case(ps)
      S_ready: begin
        if (start_shift) ns = S_check;
        else ns = S_ready;
      end
      S_check: begin
        if (k == 0) ns = S_done;
        else if (has_line) ns = S_shift;
        else ns = S_check;
      end
      S_shift: begin
        ns = S_check;
      end
      S_done: ns = S_ready;
    endcase
  end

  // sequential logic to set current state/decide what to do
  always_ff @(posedge clk) begin
    if (reset) begin
      ps <= S_ready;
    end
    else ps <= ns;
    if (ps == S_ready) begin
      k <= 19;
      board_shift <= board_init;
    end
    // sequentially check each row
    if (ps == S_check) begin
      if (ns != S_shift) begin
		  k <= k - 1;
	  end
    end
    if (ps == S_shift) begin
      for (int i = 19; i > 0; i--) begin
        if (i > k) begin
          continue;
        end
        // shift in paralllel
        board_shift[i] <= board_shift[i - 1];
      end
      // reset k to check all rows again
      k <= 19;
    end
  end

endmodule
