`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/29/2025 05:35:53 PM
// Design Name: 
// Module Name: tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module wallace8x8_tb;

reg signed [7:0] x, y;
wire signed [15:0] p;

wallace8x8 uut (.x(x), .y(y), .p(p));

initial begin
    $display("Testing wallace8x8...");
    // Test case 1: 1 * 2
    x = 8'sd1;
    y = 8'sd2;
    #10;
    $display("1 * 2 = %0d (expected 2)", p);
    
    // Test case 2: 3 * (-1)
    x = 8'sd3;
    y = -8'sd1;
    #10;
    $display("3 * (-1) = %0d (expected -3)", p);
    
    // Test case 3: 2 * 1
    x = 8'sd2;
    y = 8'sd1;
    #10;
    $display("2 * 1 = %0d (expected 2)", p);
    
    // Test case 4: 2 * (-1)
    x = 8'sd2;
    y = -8'sd1;
    #10;
    $display("2 * (-1) = %0d (expected -2)", p);
    
    $finish;
end

endmodule
