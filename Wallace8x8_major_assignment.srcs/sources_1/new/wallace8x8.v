`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/29/2025 05:33:52 PM
// Design Name: 
// Module Name: wallace8x8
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

module wallace8x8(x,y,p);
input [7:0] x,y;
  
output [15:0] p;

wire [6:0] ip0,ip1,ip2,ip3,ip4,ip5,ip6,ip7;
wire [7:0] si,iip;
wire [6:0] s1,s2,s3,s4,s5,s6;
wire [7:0] c1,c2,c3,c4,c5,c6,c7;
//wire c;
  
// first AND array
and_array I0(y[0], x, {ip0[5:0],p[0]}, si[0]);
not I1(ip0[6],si[0]);

// second AND array and NOT GATES
and_array I2(y[1], x, ip1, si[1]);

//third
and_array I3(y[2], x, ip2, si[2]);

//fourth
and_array I4(y[3], x, ip3, si[3]);

//fifth
and_array I5(y[4], x, ip4, si[4]);

//sixth
and_array I6(y[5], x, ip5, si[5]);

//seventh
and_array I7(y[6], x, ip6, si[6]);

//eight
wire niip7;
and_array I8(y[7], x, iip[6:0], niip7);
not I9(iip[7], niip7);

xor I10(ip7[0],y[7],iip[0]);
xor I11(ip7[1],y[7],iip[1]);
xor I12(ip7[2],y[7],iip[2]);
xor I13(ip7[3],y[7],iip[3]);
xor I14(ip7[4],y[7],iip[4]);
xor I15(ip7[5],y[7],iip[5]);
xor I16(ip7[6],y[7],iip[6]);
xnor I17(si[7],y[7],iip[7]);

  

adder_array I18(si[0], ip0, {si[1],ip1}, ip2, s1, c1, p[1]);


adder_array I19(si[2], s1, c1, ip3, s2, c2, p[2]);


adder_array I20(si[3], s2, c2, ip4, s3, c3, p[3]);


adder_array I21(si[4], s3, c3, ip5, s4, c4, p[4]);


adder_array I22(si[5], s4, c4, ip6, s5, c5, p[5]);


adder_array I23(si[6], s5, c5, ip7, s6, c6, p[6]);

  

FA I24(s6[0],c6[0],y[7],c7[0],p[7]);
FA I25(s6[1],c6[1],c7[0],c7[1],p[8]);
FA I26(s6[2],c6[2],c7[1],c7[2],p[9]);
FA I27(s6[3],c6[3],c7[2],c7[3],p[10]);
FA I28(s6[4],c6[4],c7[3],c7[4],p[11]);
FA I29(s6[5],c6[5],c7[4],c7[5],p[12]);
FA I30(s6[6],c6[6],c7[5],c7[6],p[13]);
FA I31(si[7],c6[7],c7[6],c7[7],p[14]);

xor I32(p[15],1'b1,c7[7]);

endmodule
