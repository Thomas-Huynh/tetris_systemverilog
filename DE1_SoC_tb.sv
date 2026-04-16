`timescale 1 ps / 1 ps

module DE1_SoC_tb();

  logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
  logic [9:0] LEDR;
  logic [3:0] KEY;
  logic [9:0] SW;
  logic CLOCK_50;
  logic [7:0] VGA_R;
  logic [7:0] VGA_G;
  logic [7:0] VGA_B;
  logic VGA_BLANK_N;
  logic VGA_CLK;
  logic VGA_HS;
  logic VGA_SYNC_N;
  logic VGA_VS;

  DE1_SoC dut(.*);

  logic clk;
  assign CLOCK_50 = clk;
  parameter CLOCK_PERIOD = 10;
  initial begin
    clk <= 0;
    forever #(CLOCK_PERIOD/2) clk <= ~clk;
  end

  initial begin
    SW[9] <= 1; SW[0] <= 1; KEY[3] <= 1; KEY[1] <= 1; KEY[0] <= 1; @(posedge clk);
    SW[9] <= 0; SW[0] <= 0; SW[1] <= 1;                            @(posedge clk);
                                                                   repeat(10) @(posedge clk);
                                         KEY[1] <= 0;              #500000;
                                                                   #500000;
                            KEY[3] <= 0; KEY[1] <= 1;              #500000;
                            KEY[3] <= 1;              KEY[0] <= 0; #500000;


    // all the way to the left
    for (int i = 0; i < 10; i++) begin
        KEY[3] <= 0; #500000;
        KEY[3] <= 1; #500000;
    end

    // all the way to the right
    for (int i = 0; i < 12; i++) begin
        KEY[0] <= 0; #500000;
        KEY[0] <= 1; #500000;
    end

    // back to middle
    for (int i = 0; i < 5; i++) begin
        KEY[3] <= 0; #500000;
        KEY[3] <= 1; #500000;
    end

    // rotate
    for (int i = 0; i < 4; i++) begin
        KEY[1] <= 0; #500000;
        KEY[1] <= 1; #500000;
    end

    repeat(100) @(posedge clk);
    $stop;
  end
endmodule
