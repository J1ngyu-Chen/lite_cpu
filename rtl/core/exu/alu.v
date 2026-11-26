`include "../../define.vh"

/*
    0000 nop
    0001 add  
    0010 sub
    0011 slt
    0100 sltu
    0101 xor
    0110 or
    0111 and
    1000 sll
    1001 srl
    1010 sra
 */

module alu(
    input  [3:0]  op,
    input  [31:0] src1, src2,
    output [31:0] rslt
);
    wire op_add  = op == 4'b0001;
    wire op_sub  = op == 4'b0010;
    wire op_slt  = op == 4'b0011;
    wire op_sltu = op == 4'b0100;
    wire op_xor  = op == 4'b0101;
    wire op_or   = op == 4'b0110;
    wire op_and  = op == 4'b0111;
    wire op_sll  = op == 4'b1000;
    wire op_srl  = op == 4'b1001;
    wire op_sra  = op == 4'b1010;

    assign rslt = op_add  ? src1 + src2:
                  op_sub  ? src1 - src2:
                  op_slt  ? {31'd0, $signed(src1) < $signed(src2)}:
                  op_sltu ? {31'd0, src1 < src2}:
                  op_xor  ? src1 ^ src2:
                  op_or   ? src1 | src2:
                  op_and  ? src1 & src2:
                  op_sll  ? src1 << src2:
                  op_srl  ? src1 >> src2:
                  op_sra  ? {$signed(src1) >>> src2[5:0]}:
                            32'd0;

endmodule
