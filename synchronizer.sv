// Synchronizer to deal with metastability by passing input through 2 DFFS
// Inputs:
//   clock: clock to synchronize both flip flops
//   in: input to be synchronized
// Outputs:  
//   out: stable output
module synchronizer #(parameter N=1) (
  input logic clock, 
  input logic [N-1:0] in, 
  output logic [N-1:0] out
);
	// internal signals
	logic [N-1:0] inbetween;
	///flipflop
	always_ff @(posedge clock) begin
		inbetween <= in;
		out <= inbetween;
	end // always_ff
endmodule // synchronizer