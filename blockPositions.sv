// Module that will keep track of the current piece and internal state of the board
// Input signals:
//  clk: Clock signal to drive synchronization
//  reset: Reset signal
//  start: Signal to start the game
//  board_ready: Signal from the board drawer that it is ready/done drawing
//  game_input: 3 bit signal to determine which input we are using (comes from an input buffer)
// Output signals:
//  board_out: Output array that shows what to draw
//  next_input: Signal for the input buffer to read
//  begin_draw: Signal to the board drawer to start drawing
//  done: The game has been completed
module blockPositions(
  input logic clk, reset, start, board_ready,
  input logic [2:0] game_input,
  output logic [19:0][9:0] board_out,
  output logic next_input, begin_draw, done
);

  // control/status signals to allow control/datapath to communicate with each other
  logic load_init, load_block;
  logic move_left, move_right, rotate, move_down;
  logic lock_board, shift_board;
  logic coll_up, coll_down, coll_left, coll_right, can_rotate;
  logic done_shift;

  // instantiate control/datapath modules
  blockPositions_ctrl ctrl(.*);
  blockPositions_datapath datapath(.*);

endmodule
