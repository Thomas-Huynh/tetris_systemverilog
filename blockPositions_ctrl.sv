// Ctrl module for blockPositions
// Input signals:
//  clk: Clock that drives synchronization
//  reset: Reset signal
//  start: Signal for the game to start
//  board_ready: Signal from the board drawer to confirm that board is done drawing
//  game_input: A 3 bit signal that gives the input we use, it is stored in a movement buffer until use
// Output signals:
//  next_input: A signal to tell the movement buffer to give a new movement signal
//  begin_draw: A signal for the board to start redrawing
//  done: A signal that shows that the game is done
// --------------------------------------------------------------------------------
// Status signals:
//  coll_up:  A block has reached the top
//  coll_down: The current piece has touched the floor/another piece by the bottom
//  coll_left: The current piece has touched the left wall/another piece by the left
//  coll_right: The current piece has touched the right wall/another piece by the right
//  can_rotate: Can the piece rotate?
//  done_shift: The shifting phase has been completed
// Control signals:
//  load_init: load initial values (e.g. board state)
//  load_block: load a new tetris block to use
//  move_left: move the tetris block one unit to the left
//  move_right: move the tetris block one unit to the right
//  move_down: move the tetris block one unit down
//  rotate: rotate the tetris block
//  lock_board: assimilate the tetris block into the board's structure
//  shift_board: check (and clear/shift if necessary) the board for completely filled rows

module blockPositions_ctrl(
  input logic clk, reset, start, board_ready,
  input logic [2:0] game_input,
  output logic next_input, begin_draw, done,

  input logic coll_up, coll_down, coll_left, coll_right, can_rotate,
  input logic done_shift,
  output logic load_init, load_block,
  output logic move_left, move_right, rotate, move_down,
  output logic lock_board, shift_board
);

  enum logic [3:0] {S_idle = 4'd0, S_checkTop = 4'd1, S_genBlock = 4'd2, S_waitBoard = 4'd3, S_move = 4'd4, S_lock = 4'd5, S_shift = 4'd6, S_done = 4'd7, S_waitBlock = 4'd8} ps, ns;

  // create same variables based on game input for better readability
  logic down_in, left_in, right_in, rotate_in;
  assign down_in = (game_input == 3'b011);
  assign left_in = (game_input == 3'b010);
  assign right_in = (game_input == 3'b001);
  assign rotate_in = (game_input == 3'b000);

  // combinational state logic to determine game flow
  always_comb begin
    case(ps)
	   S_idle: begin
		  if (start) ns = S_checkTop;
		  else ns = S_idle;
		end
		S_checkTop: begin
		  if (coll_up) ns = S_done;
		  else ns = S_genBlock;
		end
		S_genBlock: ns = S_waitBlock;
		S_waitBlock: ns = S_waitBoard;
		S_waitBoard: begin
		  if (board_ready) ns = S_move;
		  else ns = S_waitBoard;
		end
		S_move: begin
		  if (coll_down) ns = S_lock;
		  else ns = S_waitBoard;
		end
	   S_lock: ns = S_shift;
		S_shift: begin
        if (done_shift) begin
          ns = S_checkTop;
        end
        else ns = S_shift;
		end
		S_done: begin
		  if (start) ns = S_done;
		  else ns = S_idle;
		end
   endcase
  end

  // sequential logic to shift states
  always_ff @(posedge clk) begin
    if (reset) ps <= S_idle;
	 else ps <= ns;
  end

  // output signals are assigned based on state/extra inputs
  assign load_init = (ps == S_idle) && start;
  assign load_block = (ps == S_genBlock);
  assign move_left = (ps == S_move && !down_in && left_in && !coll_left);
  assign move_right = (ps == S_move && !down_in && !left_in && right_in && !coll_right);
  assign rotate = (ps == S_move && !down_in && !left_in && !right_in && rotate_in && can_rotate);
  assign move_down = (ps == S_move) && down_in && !coll_down;
  assign lock_board = (ps == S_lock);
  assign shift_board = (ps == S_shift);
  assign next_input = (ps == S_move);
  assign done = (ps == S_done);
  assign begin_draw =  (ps == S_waitBoard);
endmodule
