`include "../../define.vh"

module ifu (
    input clk_i,
    input rst_ni,

    input         exu_valid_i,
    input         exu_branch_taken_i,
    input  [31:0] exu_branch_target_i,
    input  [31:0] exu_pc_seq_i,
    input         exu_pred_taken_i,
    input  [31:0] exu_pred_target_i,

    output [4:0]  rf_raddr_o,
    input  [31:0] rf_rdata_i,

    output [31:0] instr
);

    wire dec_rvop_jal;
    wire dec_rvop_jalr;
    wire dec_rvop_branch;
    wire [31:0] imm;

    wire        pred_taken;
    wire [31:0] pred_target;

    wire [31:0] pc_cur;
    wire [31:0] pc_next;

    ifetch ifetch (
        .clk          (clk),
        .rst_n        (rst_n),
        .en           (en),
        .pc_cur       (pc_cur),
        .mem_req_valid(mem_req_valid),
        .mem_req_ready(mem_req_ready),
        .mem_req_addr (mem_req_addr),
        .mem_rsp_valid(mem_rsp_valid),
        .mem_rsp_ready(mem_rsp_ready),
        .mem_rsp_rdata(mem_rsp_rdata),
        .mem_rsp_error(mem_rsp_error),
        .instr        (instr)
    );

    ifdec ifdec (
        .instr_i          (instr),
        .dec_rvop_jal_o   (dec_rvop_jal),
        .dec_rvop_jalr_o  (dec_rvop_jalr),
        .dec_rvop_branch_o(dec_rvop_branch),
        .rs1_addr_o       (rf_raddr_o),
        .imm_o            (imm)
    );

    wire [31:0] bpu_base = dec_rvop_jalr ? rf_rdata_i : imm;
    wire        bpu_req_valid = dec_rvop_jal && dec_rvop_jalr && dec_rvop_branch;
    bpu bpu (
        .valid_i      (bpu_req_valid),
        .base_i       (bpu_base),
        .offset_i     (imm),
        .pred_taken_o (pred_taken),
        .pred_target_o(pred_target)
    );

    pc_ctrl pc_ctrl (
        .pred_taken_i       (pred_taken),
        .pred_target_i      (pred_target),
        .exu_valid_i        (exu_valid_i),
        .exu_branch_taken_i (exu_branch_taken_i),
        .exu_branch_target_i(exu_branch_target_i),
        .exu_pc_seq_i       (exu_pc_seq_i),
        .exu_pred_taken_i   (exu_pred_taken_i),
        .exu_pred_target_i  (exu_pred_target_i),
        .pc_cur             (pc_cur),
        .pc_next            (pc_next)
    );

    pc pc (
        .clk_i,
        .rst_ni,
        .pc_next(pc_next),
        .pc_cur (pc_cur)
    );
    
endmodule
