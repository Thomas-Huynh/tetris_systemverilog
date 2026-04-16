// Datapath module for the blockPositions
// Input signals:
//  clk: The clock to drive synchronization
//  reset: the reset signal
// Output signals:
//  board_out: The array representation of the board we want to draw
// --------------------------------------------------------------------------------
// Control signals:
//  load_init: Load initial values (e.g. board data)
//  load_block: Load a new block
//  move_left: move the piece one unit to the left
//  move_right: move the piece one unit to the right
//  move_down: move the piece one unit down
//  rotate: rotate the piece clockwise
//  lock_board: assimilate thew new piece into the board
//  shift_board: check (and clear/shift if necessary) the board for completed rows
// Status signals:
//  coll_up: Have we reached the top of the board
//  coll_down: Has the current piece reached the bottom/touched a part of the board by the bottom
//  coll_left: Has the current piece touched the left wall/a part of the board on the left
//  coll_right: Has the current pieced touched the right wall/a part of teh board on the right
//  can_rotate: Can the piece rotate?
//  done_shift: Signal to show that the board is finished shifting
module blockPositions_datapath(
  input logic clk, reset,
  output logic [19:0][9:0] board_out,

  input logic load_init, load_block,
  input logic move_left, move_right, rotate, move_down,
  input logic lock_board, shift_board,
  output logic coll_up, coll_down, coll_left, coll_right, can_rotate,
  output logic done_shift
);

  // local registers/arrays that will be used
  // the most important are piece_curr and board_internal
  // piece_curr is the current piece that we are using
  // board_internal represents the current state of the board (without the piece)
  logic [2:0][2:0] piece_curr, piece_rot;
  logic [2:0] piece_sel;
  logic [4:0] rom_addr;
  logic [1:0] rot_amt;
  logic [19:0][9:0] board_internal, board_shift;
  logic [3:0] pieceX;
  logic [4:0] pieceY;
  logic start_shift;

  // instantiate helper modules
  piece_generator p(.clk, .reset, .piece_sel);
  shift s(.clk, .reset, .start_shift(shift_board), .board_init(board_internal), .done(done_shift), .board_shift);
  rom r(.clock(clk), .address_a(rom_addr + {3'b0, rot_amt}), .address_b(rom_addr + {3'b0, rot_amt} + 5'b1), .q_a(piece_curr), .q_b(piece_rot));

  // declare function of each control signal
  always_ff @(posedge clk) begin
    if (load_init) begin
	   board_internal <= 0;
    end
	 if (load_block) begin
	   // rom_addr needs to be divisible by 4 (we start with canonical rotation of the piece)
	   rom_addr[4:2] <= piece_sel;
	   pieceX <= 4'd5;
	   pieceY <= 5'd1;
	   rot_amt <= 0;
	 end
	 if (move_left) begin
      pieceX <= pieceX - 1;
	 end
	 if (move_right) begin
	   pieceX <= pieceX + 1;
	 end
	 if (rotate) begin
	   rot_amt <= rot_amt + 1;
	 end
	 if (move_down) begin
	   pieceY <= pieceY + 1;
	 end
	 if (lock_board) begin
		for (int i = 0; i < 3; i++) begin
		  for (int j = 0; j < 3; j++) begin
		    board_internal[pieceY - i][pieceX + j] <= piece_curr[2 - i][j] | board_internal[pieceY - i][pieceX + j];
		  end
		end
	 end
	 if (shift_board) begin
       if (done_shift) board_internal <= board_shift;
	 end
  end

  always_comb begin
    // board_out should just be the internal board with the piece overlayed on top of it
	 board_out = board_internal;
	 for (int i = 0; i < 3; i++) begin
	   for (int j = 0; j < 3; j++) begin
		  board_out[pieceY-i][pieceX+j] = piece_curr[2-i][j] | board_internal[pieceY-i][pieceX+j];
		end
	 end

	 coll_up = board_internal[0] > 0;

	 // coll_down if there is a filled spot under a filled spot in the shape
	 // guaranteed that at least one part of piece is on the bottom of piece_curr
	 coll_down = (pieceY == 19);
	for (int i = 0; i < 3; i++) begin
	  for (int j = 0; j < 3; j++) begin
	    if (coll_down == 1) break;
		  coll_down = piece_curr[2 - i][j] && board_internal[pieceY - i + 1][pieceX + j];
	  end
	end

	// coll_right if it touches the right wall/part of the board
	// will have to actually calculate if piece touches right wall
	coll_right = 0;
	for (int j = 0; j < 3; j++) begin
	  for (int i = 0; i < 3; i++) begin
	    if (coll_right == 1) break;
		  coll_right = piece_curr[2 - i][j] && board_internal[pieceY - i][pieceX + j + 1] || (pieceX + j == 9) && piece_curr[2-i][j];
	  end
    end

	// coll_left if it touches the left wall/part of the board
	coll_left = (pieceX == 0);
	  for (int j = 0; j < 3; j++) begin
	    for (int i = 0; i < 3; i++) begin
		  if (coll_left == 1) break;
		  coll_left = piece_curr[2 - i][j] && board_internal[pieceY - i][pieceX + j - 1];
		end
	end

	// checks the piece it will rotate into to see if it is inside the board
	can_rotate = 1;
	  for (int i = 0; i < 3; i++) begin
	    for (int j = 0; j < 3; j++) begin
		  if (can_rotate == 0) break;
		  can_rotate = ~(piece_rot[2-i][j] && (pieceX + j > 9) || piece_rot[2-i][j] && board_internal[pieceY-i][pieceX+j]);
		end
	 end
  end

endmodule
