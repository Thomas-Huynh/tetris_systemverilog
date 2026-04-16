module drawBoard(input logic clk, reset, en,
					  input logic [10:0] inputX, inputY,
					  input logic [19:0][9:0] inputArray,
					  output logic [10:0] x, y
					  );
	
	logic [10:0] xDraw, yDraw;
	enum logic [1:0] {idle = 2'b00, done = 2'b01, draw = 2'b10, drawBlock = 2'b11} ps, ns;
	logic [19:0][9:0] board;
	logic doneBlock;
	logic [3:0] xCount;
	logic [4:0] yCount;
	
	
	blockDraw b(.clk, .en(en && ps==drawBlock), .init(reset), .inputX(xDraw), 
					.inputY(yDraw), .x, .y, .doneBlock);
	
	
	always_comb begin
		case(ps)
			idle: begin
				if (en) begin
					ns = draw;
				end
				else begin
					ns = idle;
				end
			end
		
			
			draw: begin
				if (yCount == 5'd20) begin
					ns = done;
				end
				else begin
					ns = draw;
				end
			end
			
			drawBlock: begin
				if (doneBlock) begin
					ns = draw;
				end
				else begin
					ns = drawBlock;
				end
			end
			
			done: ns = idle;
		endcase
	end
	
	always_ff @(posedge clk) begin
		if (reset) begin
			ps <= idle;
		end
		else begin
			ps <= ns;
		end
		if (ps == draw) begin
		  board <= inputArray;
		  xDraw <= 11'd150;
		  yDraw <= 11'd150;
		end
		if (ps == draw) begin
		  if (xCount < 10) begin
		    xCount <= xCount + 1;
		  end
		  else begin
		    xCount <= 0;
			 yCount <= yCount + 1;
		  end
		end
	end
	
endmodule
