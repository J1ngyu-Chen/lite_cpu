`include "../../define.vh"

/*
    000 nocnd
    001 beq
    010 bne
    011 blt
    100 bge
    101 bltu
    110 bgeu
*/

module bru(
    input  [2:0]  op_i,
    input  [31:0] cmp1_i, cmp2_i,
    input  [31:0] pc_i, base_i, offset_i,

    output        taken_o,
    output [31:0] target_o,
    output [31:0] pc_seq_o
);

    assign pc_seq_o = pc_i + 'd4;

    assign taken_o = (op_i == 'd1) ? cmp1_i == cmp2_i                   :
                     (op_i == 'd2) ? cmp1_i != cmp2_i                   :
                     (op_i == 'd3) ? $signed(cmp1_i) < $signed(cmp2_i)  :
                     (op_i == 'd4) ? $signed(cmp1_i) >= $signed(cmp2_i) :
                     (op_i == 'd5) ? cmp1_i < cmp2_i                    :
                     (op_i == 'd6) ? cmp1_i >= cmp2_i                   : '1;

    assign target_o = base_i + offset_i + offset_i;
    
endmodule
