`include "../../define.vh"

/*
    000 nop
    001 ncond
    010 beq
    011 bne
    100 blt
    101 bge
    110 bltu
    111 bgeu
*/

module bru(
    input  [2:0]  op,
    input  [31:0] cmp_src1, cmp_src2,

    output        br_taken,
    input  [31:0] br_base, br_offset,
    output [31:0] br_dest
);
    wire op_ncond = op == 3'b001;
    wire op_beq   = op == 3'b010;
    wire op_bne   = op == 3'b011;
    wire op_blt   = op == 3'b100;
    wire op_bge   = op == 3'b101;
    wire op_bltu  = op == 3'b110;
    wire op_bgeu  = op == 3'b111;

    assign br_taken = op_ncond ? 1'b1:
                      op_beq   ? cmp_src1 == cmp_src2:
                      op_bne   ? cmp_src1 != cmp_src2:
                      op_blt   ? $signed(cmp_src1) < $signed(cmp_src2):
                      op_bge   ? $signed(cmp_src1) >= $signed(cmp_src2):
                      op_bltu  ? cmp_src1 < cmp_src2:
                      op_bgeu  ? cmp_src1 >= cmp_src2:
                                 1'b0;

    assign br_dest = br_base + br_offset;


endmodule
