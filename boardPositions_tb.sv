module boardPositions_tb();
  logic clk, reset, start;
  logic [2:0] game_input;
  logic [19:0][9:0] board_out;
  logic next_input, done;

  boardPositions dut(.*);

  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
    forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end

  initial begin
    reset <= 1; start <= 0; game_input <= 3'b111; @(posedge clk);
    reset <= 0;                                   @(posedge clk);
                start <= 1;                       @(posedge clk);
                                                  @(posedge clk);
                                                  repeat(5) @(posedge clk);
                            game_input <= 3'b011; @(posedge clk);
                                                  repeat(20) @(posedge clk);
                            game_input <= 3'b010; @(posedge clk);
                                                  repeat(2) @(posedge clk);
                            game_input <= 3'b001; @(posedge clk);
                                                  repeat(3) @(posedge clk);
                            game_input <= 3'b000; @(posedge clk);
                                                  repeat(3) @(posedge clk);
                            game_input <= 3'b111; @(posedge clk);
                                                  repeat(20) @(posedge clk);
                                                  @(posedge done);
    $stop;
  end
endmodule
