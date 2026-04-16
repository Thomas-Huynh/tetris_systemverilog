// 3 bit LFSR for pseudo-randomness to generate new pieces
// Input Signals:
//  clk: Clock that drives synchronization
//  reset: Reset signal
// Output Signals:
//  piece_sel: The 3-bit piece selector
module piece_generator (
	input logic clk, reset,
	output logic [2:0] piece_sel
);
  logic [2:0] res;
  always_ff @(posedge clk)
    if(reset) begin
      res <= 3'b111;
	 end
	else begin
	  res[1] <= res[0];
	  res[2] <= res[1];
	  res[0] <= res[1] ^ res[2];
    end

  assign piece_sel = res;

endmodule
