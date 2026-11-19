`include "../../define.vh"

/*  
    0000 add  
    0001 sub
    0010 slt
    0011 sltu
    0100 xor
    0101 or
    0110 and
    0111 sll
    1000 srl
    1001 sra
 */

module alu(
    input clk,
    input rst_n,
    input en,

    input  [3:0]  op,
    input  [`DW-1:0] a, b,
    output [`DW-1:0] rslt
);
    wire [`DW-1:0] rslt_d;
    
    assign rslt_d = (op == 4'b0000) ? a + b:
                    (op == 4'b0001) ? a - b:
                    (op == 4'b0010) ? {{(`DW-1){1'b0}}, $signed(a) < $signed(b)}:
                    (op == 4'b0011) ? {{(`DW-1){1'b0}}, a < b}:
                    (op == 4'b0100) ? a ^ b:
                    (op == 4'b0101) ? a | b:
                    (op == 4'b0110) ? a & b:
                    (op == 4'b0111) ? a << b:
                    (op == 4'b1000) ? a >> b:
                    (op == 4'b1001) ? {$signed(a) >>> b[5:0]}:
                                      `DW'd0;

    dfflr#(`DW) dfflr(clk, rst_n, en, rslt_d, rslt);

endmodule
