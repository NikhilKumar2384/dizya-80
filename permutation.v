`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.10.2026 01:57:42
// Design Name: 
// Module Name: permutation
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


module permutation(
input [119:0]C,
output [119:0]state_out

    );
        assign state_out = {
    C[14:0],    // W7
    C[74:60],   // W3
    C[29:15],   // W6
    C[89:75],   // W2
    C[44:30],   // W5
    C[104:90],  // W1
    C[59:45],   // W4
    C[119:105]  // W0
};

endmodule
