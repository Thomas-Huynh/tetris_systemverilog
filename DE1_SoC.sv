/* Top level module of the FPGA that takes the onboard resources
   as input and outputs the lines drawn from the VGA port.

  Inputs:
    KEY 			- On board keys of the FPGA
    SW 			- On board switches of the FPGA
    CLOCK_50 		- On board 50 MHz clock of the FPGA

  Outputs:
    HEX 			- On board 7 segment displays of the FPGA
    LEDR 			- On board LEDs of the FPGA
    VGA_R 			- Red data of the VGA connection
    VGA_G 			- Green data of the VGA connection
    VGA_B 			- Blue data of the VGA connection
    VGA_BLANK_N 	- Blanking interval of the VGA connection
    VGA_CLK 		- VGA's clock signal
    VGA_HS 		- Horizontal Sync of the VGA connection
    VGA_SYNC_N 	- Enable signal for the sync of the VGA connection
    VGA_VS 		- Vertical Sync of the VGA connection
 */
module DE1_SoC (HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, LEDR, SW, CLOCK_50,
	VGA_R, VGA_G, VGA_B, VGA_BLANK_N, VGA_CLK, VGA_HS, VGA_SYNC_N, VGA_VS);

	output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output logic [9:0] LEDR;
	input logic [3:0] KEY;
	input logic [9:0] SW;
	input CLOCK_50;
	output [7:0] VGA_R;
	output [7:0] VGA_G;
	output [7:0] VGA_B;
	output VGA_BLANK_N;
	output VGA_CLK;
	output VGA_HS;
	output VGA_SYNC_N;
	output VGA_VS;

	// turn off unwanted hexes/LEDS
	assign LEDR[9:0] = 0;
	assign HEX3 = '1;
	assign HEX4 = '1;
	assign HEX5 = '1;

	// line drawing logics
	logic [10:0] x0, y0, x1, y1, x, y, blockX, blockY, resetX, resetY;

	// synchronize reset/start switches
	logic SW0;
	synchronizer sw0 (.clock(CLOCK_50), .in(SW[0]), .out(SW0));

	logic SW9;
	synchronizer sw9 (.clock(CLOCK_50), .in(SW[9]), .out(SW9));

	logic SW1;
	synchronizer sw1 (.clock(CLOCK_50), .in(SW[1]), .out(SW1));

	logic reset, hard_reset;
	assign reset = SW0 | SW9;
	assign hard_reset = SW9;
	logic resetting;

	// synchronizes/edge detects keys to use as input signals
	logic left, right, rotate;
	logic KEY0, KEY3, KEY1;
	synchronizer key0 (.clock(CLOCK_50), .in(KEY[0]), .out(KEY0));
	synchronizer key3 (.clock(CLOCK_50), .in(KEY[3]), .out(KEY3));
	synchronizer key1 (.clock(CLOCK_50), .in(KEY[1]), .out(KEY1));

	edge_detector le (.clk(CLOCK_50), .reset, .in(~KEY3), .out(left));
	edge_detector ri (.clk(CLOCK_50), .reset, .in(~KEY0), .out(right));
	edge_detector ro (.clk(CLOCK_50), .reset, .in(~KEY1), .out(rotate));

	logic [19:0][9:0] inputArray, board;
	logic unsigned [3:0] xCount;
	logic unsigned [4:0] yCount;
	logic color;

	// VGA framebuffer: draws pixels based on (x,y) and pixel_color
	// we instantiate this to draw the pixels we want to draw
	// pixel_color is ~resetting so that it will draw a non background color when not resetting
	VGA_framebuffer fb (
		.clk50			(CLOCK_50),
		.reset			(hard_reset),
		.x,
		.y,
		.pixel_color	(resetting ? 1'b0 : board[yCount][xCount]),
		.pixel_write	(1'b1),
		.VGA_R,
		.VGA_G,
		.VGA_B,
		.VGA_CLK,
		.VGA_HS,
		.VGA_VS,
		.VGA_BLANK_n	(VGA_BLANK_N),
		.VGA_SYNC_n		(VGA_SYNC_N));


	// if resetting, x = resetX value, otherwise equals blockX, same for y
	assign x = (resetting) ? resetX : blockX;
	assign y = (resetting) ? resetY : blockY;

	clearBoard sweep (.clk(CLOCK_50), .en(reset), .init(hard_reset), .x(resetX), .y(resetY), .resetting);

	// set up local variables for inter-module communication
	logic init, incrX, incrY;
	logic [10:0] xDraw, yDraw;
	logic next_input, done;
	logic [2:0] game_input;
	logic board_ready, begin_draw;

	movement m(.clk(CLOCK_50), .reset, .left_in(left), .right_in(right), .rotate_in(rotate), .next_input, .game_input);
	blockPositions bp(.clk(CLOCK_50), .reset, .start(SW1), .game_input, .board_ready, .board_out(inputArray), .next_input, .done, .begin_draw);

	drawBoard c(.clk(CLOCK_50), .reset, .en(begin_draw), .xDraw, .yDraw, .board, .x(blockX), .y(blockY), .incrX, .incrY, .init, .xCount, .yCount, .board_ready);
	drawBoardDatapath d(.xDraw, .yDraw, .incrX, .incrY, .init, .clk(CLOCK_50), .reset, .inputArray, .board, .xCount, .yCount);

    // show HEX lights for finished game ("rIP")
	assign HEX0 = done ? 7'b0001100 : 7'b1111111;
	assign HEX1 = done ? 7'b1001111 : 7'b1111111;
	assign HEX2 = done ? 7'b0101111 : 7'b1111111;

endmodule  // DE1_SoC
