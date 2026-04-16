module shift_tb();

  logic clk, reset;
  logic start_shift;
  logic [19:0][9:0] board_init;
  logic [19:0][9:0] board_shift;
  logic done;

  shift dut(.*);

  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
    forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end

  initial begin
    board_init[19] <= 10'b1111111111;
    board_init[18] <= 10'b1101101101;
    board_init[17] <= 10'b0010010010;
    board_init[16:0] <= 0;
    reset <= 1; start_shift <= 0; @(posedge clk);
    reset <= 0;                   @(posedge clk);
                start_shift <= 1; @(posedge clk);
    @(posedge done);
    $display("%b\n", board_shift[17]);
    $display("%b\n", board_shift[18]);
    $display("%b\n", board_shift[19]);
    $stop;
  end
endmodule
