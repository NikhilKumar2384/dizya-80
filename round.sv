`timescale 1ns / 1ps

module round(
input [119:0]state_in,
output [119:0]state_out
    );
   
   // stage 1         lfsr
   wire [119:0] A;
   genvar i;
   generate for (i=1; i<=24;i++)begin  : lfsr_s
   
   lfsr l (state_in[(5*i)-1 :(5*(i-1)) ],  A[(5*i)-1 :(5*(i-1)) ]);
   end
   endgenerate
 
   // stage 2       sbox
   
   wire [119:0] B;
   
    genvar j;
   generate for (j=1; j<=24;j++)begin  : sbox_s
   
   dizy_sbox s (A[(5*j)-1 :(5*(j-1)) ],  B[(5*j)-1 :(5*(j-1)) ]);
   end
   endgenerate
   
   // stage 3  M matrix
    
    wire [119:0]C;
    genvar k;
    generate for (k =1 ; k<=4 ; k++) begin : linear_change
    dizy80_linear_layer m (B[(30*k)-1 : (30*(k-1))], C[(30*k)-1 : (30*(k-1))] );
    end
    endgenerate
 
   // stage 4 permutation
   
permutation p(C,state_out);


endmodule
