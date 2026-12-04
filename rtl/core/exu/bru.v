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
    input  [2:0]  op_i,

    input  [31:0] src1_i, src2_i,
    output        br_taken_o,

    input  [31:0] base_i, offset_i,
    output [31:0] dest_o
);
    wire op_ncond = op_i == 3'b001;
    wire op_beq   = op_i == 3'b010;
    wire op_bne   = op_i == 3'b011;
    wire op_blt   = op_i == 3'b100;
    wire op_bge   = op_i == 3'b101;
    wire op_bltu  = op_i == 3'b110;
    wire op_bgeu  = op_i == 3'b111;

    assign br_taken_o = op_ncond ? 1'b1:
                        op_beq   ? src1_i == src2_i:
                        op_bne   ? src1_i != src2_i:
                        op_blt   ? $signed(src1_i) < $signed(src2_i):
                        op_bge   ? $signed(src1_i) >= $signed(src2_i):
                        op_bltu  ? src1_i < src2_i:
                        op_bgeu  ? src1_i >= src2_i:
                                   1'b0;

    assign dest_o = base_i + offset_i;


endmodule
