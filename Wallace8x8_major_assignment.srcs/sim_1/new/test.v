`timescale 1ns / 1ps

module matrix_mult_tb;
reg clk;
reg rst;
reg wrt_en;
reg signed [7:0] din;
wire signed [16:0] dout;

matrix_mult uut (
    .clk(clk),
    .rst(rst),
    .wrt_en(wrt_en),
    .din(din),
    .dout(dout)
    );

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    $display("Starting simulation...");
    rst = 1;
    wrt_en = 0;
    din = 8'b0;

    // Apply reset
    #20; 
    rst = 0;
    @(posedge clk); 
    wrt_en = 1;     
    @(posedge clk); 


    $display("Time=%0t: Loading inputs for A and B...", $time);

    // Matrix A
    // Row 0: [1, 2, 3, 4]
    din = 8'sd1;  #10; 
    din = 8'sd2;  #10; 
    din = 8'sd3;  #10;
    din = 8'sd4;  #10;
    // Row 1: [0, -1, -2, -3]
    din = 8'sd0;  #10;
    din = -8'sd1; #10;
    din = -8'sd2; #10;
    din = -8'sd3; #10;
    // Row 2: [5, 6, 7, 8]
    din = 8'sd5;  #10;
    din = 8'sd6;  #10;
    din = 8'sd7;  #10;
    din = 8'sd8;  #10;
    // Row 3: [-4, -5, -6, -7]
    din = -8'sd4; #10;
    din = -8'sd5; #10;
    din = -8'sd6; #10;
    din = -8'sd7; #10; 

    // Matrix B
    // Row 0: [2, 0, 1, -1]
    din = 8'sd2;  #10; 
    din = 8'sd0;  #10;
    din = 8'sd1;  #10;
    din = -8'sd1; #10;
    // Row 1: [1, -1, 0, 2]
    din = 8'sd1;  #10;
    din = -8'sd1; #10;
    din = 8'sd0;  #10;
    din = 8'sd2;  #10;
    // Row 2: [-1, 2, -2, 3]
    din = -8'sd1; #10;
    din = 8'sd2;  #10;
    din = -8'sd2; #10;
    din = 8'sd3;  #10;
    // Row 3: [0, 1, 4, -4]
    din = 8'sd0;  #10;
    din = 8'sd1;  #10;
    din = 8'sd4;  #10;
    din = -8'sd4; #10; 

    $display("Time=%0t: Finished loading inputs.", $time);
    wrt_en = 0;

    #170; 
    $display("Time=%0t: Simulation finished.", $time);
    $finish;
end

endmodule
