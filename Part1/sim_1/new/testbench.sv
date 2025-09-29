`timescale 1ns / 1ps

module testbench;

  logic		clk; 
  logic 		reset;

  logic 		run_i; 
  logic 		continue_i;
  logic [15:0] sw_i;
  logic [15:0] led_o;
  logic [7:0]  hex_seg_left;
  logic [3:0]  hex_grid_left;
  logic [7:0]  hex_seg_right;
  logic [15:0] memory [0:255];
  logic [3:0]  hex_grid_right;

  processor_top processor(.*);

  initial clk = 0;
  always #1 clk = ~clk;

  initial begin
    reset = 1;
    run_i = 0;
    continue_i = 0;
    sw_i = 16'h0003;
    #10;
    
    reset = 0;
    #10;
    run_i = 1;
    #20;
    run_i = 0;
    #200;
    
    sw_i = 16'h0101;
    #200

    $finish;
  end

endmodule



