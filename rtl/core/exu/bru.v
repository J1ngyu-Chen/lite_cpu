`include "../../define.vh"

/*
    000 beq
    001 bne
    010 blt
    011 bge
    100 bltu
    101 bgeu
*/

module bru(
    input clk,
    input rst_n,
    input en,
    
    input  [2:0]  op,
    input  [`DW-1:0] a, b,
    output branch_taken
);
    wire branch_taken_d;

    assign branch_taken_d = (op == 3'b000) ? a == b:
                            (op == 3'b001) ? a != b:
                            (op == 3'b010) ? $signed(a) < $signed(b):
                            (op == 3'b011) ? $signed(a) >= $signed(b):
                            (op == 3'b100) ? a < b:
                            (op == 3'b101) ? a >= b:
                                             1'b0;

    dfflr#(1) dfflr(clk, rst_n, en, branch_taken_d, branch_taken);

endmodule
