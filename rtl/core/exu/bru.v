`include "../../define.vh"

/*

    000 beq
    001 bne
    010 blt
    011 bge
    100 bltu
    101 bgeu
    110 jal
    111 jalr
*/

module bru(
    input         valid_i,
    input  [2:0]  op_i,
    input  [31:0] cmp1_i, cmp2_i,
    input  [31:0] pc_i, base_i, offset_i,

    output        valid_o,
    output [31:0] pc_seq_o,
    output        taken_o,
    output [31:0] target_o
);

    wire op_ncond = op_i == 'd0;
    wire op_beq   = op_i == 'd1;
    wire op_bne   = op_i == 'd2;
    wire op_blt   = op_i == 'd3;
    wire op_bge   = op_i == 'd4;
    wire op_bltu  = op_i == 'd5;
    wire op_bgeu  = op_i == 'd6;

    assign valid_o = valid_i;

    assign pc_seq_o = pc_i + 'd4;

    assign taken_o = op_beq  ? cmp1_i == cmp2_i:
                     op_bne  ? cmp1_i != cmp2_i:
                     op_blt  ? $signed(cmp1_i) < $signed(cmp2_i):
                     op_bge  ? $signed(cmp1_i) >= $signed(cmp2_i):
                     op_bltu ? cmp1_i < cmp2_i:
                     op_bgeu ? cmp1_i >= cmp2_i:
                               '1;

    assign target_o = base_i + offset_i + offset_i; 
    
endmodule
