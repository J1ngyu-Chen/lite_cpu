`include "../../define.vh"

module ifu (
    input clk,
    input rst_n,

    output [31:0] instr
);
    wire        dec_op_jal;
    wire        dec_op_jalr;
    wire        dec_op_branch;
    wire [31:0] base, offset;
    wire [31:0] pc_cur, pc_next;
    wire        branch_taken;

    ifetch ifetch (
        .clk  (clk),
        .rst_n(rst_n),
        .en   (en),
        .instr(instr)
    );

    predec predec (
        .instr        (instr),
        .dec_op_jal   (dec_op_jal),
        .dec_op_jalr  (dec_op_jalr),
        .dec_op_branch(dec_op_branch),
        .offset       (offset)
    );

    bpu bpu (
        .offset      (offset),
        .branch_taken(branch_taken)
    );

    pc_ctrl pc_ctrl(
        clk,
        rst_n,
        dec_op_jal,
        dec_op_jalr,
        dec_op_branch,
        branch_taken,
        mispredict,
        pc_cur,
        base,
        offset,
        pc_next
    );


    pc pc(clk, rst_n, en, pc_next, pc_cur);
    
endmodule
