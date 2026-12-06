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
    input         valid_i,
    input  [3:0]  op_i,
    input  [31:0] src1_i, src2_i,

    output        valid_o,
    output [31:0] rslt_o
);

    wire op_add  = op_i == 'd0;
    wire op_sub  = op_i == 'd1;
    wire op_slt  = op_i == 'd2;
    wire op_sltu = op_i == 'd3;
    wire op_xor  = op_i == 'd4;
    wire op_or   = op_i == 'd5;
    wire op_and  = op_i == 'd6;
    wire op_sll  = op_i == 'd7;
    wire op_srl  = op_i == 'd8;
    wire op_sra  = op_i == 'd9;

    assign valid_o = valid_i;

    assign rslt_o = op_add  ? src1_i + src2_i:
                    op_sub  ? src1_i - src2_i:
                    op_slt  ? {31'd0, $signed(src1_i) < $signed(src2_i)}:
                    op_sltu ? {31'd0, src1_i < src2_i}:
                    op_xor  ? src1_i ^ src2_i:
                    op_or   ? src1_i | src2_i:
                    op_and  ? src1_i & src2_i:
                    op_sll  ? src1_i << src2_i:
                    op_srl  ? src1_i >> src2_i:
                              {$signed(src1_i) >>> src2_i[5:0]};

endmodule
