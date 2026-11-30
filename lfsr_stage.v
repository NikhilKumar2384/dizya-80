`timescale 1ns / 1ps

module lfsr(
input [4:0] in,
output [4:0]out
    );
  
    
    assign out [3:0]= in[3:0] ^ 4'b1011;
    assign out [4]= in[4];
endmodule
