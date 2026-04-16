module boardDrawDatapath(output logic [10:0] xDraw, yDraw, input logic incrX, incrY, init, clk, reset,
								 input logic [19:0][9:0] inputArray, output logic [19:0][9:0] board,
								 output logic [3:0] xCount,
								 output logic [4:0] yCount
								 );



	always_ff @(posedge clk) begin
		if (reset || init) begin
			xDraw <= 150;
			yDraw <= 150;
			board <= inputArray;
			xCount <= 0;
			yCount <= 0;
		end
		else if (incrX) begin
			xDraw <= xDraw + 8;
			xCount <= xCount + 1;
		end
		else if (incrY) begin
			yDraw <= yDraw + 8;
			xDraw <= 150;
			yCount <= yCount + 1;
			xCount <= 0;
		end
	end
endmodule