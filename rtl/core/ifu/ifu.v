`include "../../define.vh"

module ifu (
    input clk_i,
    input rst_ni,

    // Pipeline control
    output idu_flush_o,
    output idu_stall_o,
    output exu_flush_o,
    output exu_stall_o,

    // Direct register file access
    output [4:0]  rs1_addr_o,
    input  [31:0] rs1_data_i,

    // Pipeline output
    input         ready_i,
    output        valid_o,
    output [31:0] instr_o,
    output [31:0] pc_o,
    output        pred_taken_o,
    output [31:0] pred_target_o,

    // Feedback
    input         fb_valid_i,
    input  [31:0] fb_pc_seq_i,
    input         fb_pred_taken_i,
    input  [31:0] fb_pred_target_i,
    input         fb_actual_taken_i,
    input  [31:0] fb_actual_target_i
);

    wire [31:0] instr;

    wire dec_rvop_jal;
    wire dec_rvop_jalr;
    wire dec_rvop_branch;

    wire [31:0] imm;

    wire        pred_taken;
    wire [31:0] pred_target;

    wire [31:0] pc_cur;
    wire [31:0] pc_next;

    wire flush;
    wire stall;

    ///////////
    // Fetch //
    ///////////
    fetch fetch (
        .clk_i,
        .rst_ni,
        .pc_cur_i       (pc_cur),
        .mem_req_valid_o(mem_req_valid),
        .mem_req_ready_i(mem_req_ready),
        .mem_req_addr_o (mem_req_addr),
        .mem_rsp_valid_i(mem_rsp_valid),
        .mem_rsp_ready_o(mem_rsp_ready),
        .mem_rsp_rdata_i(mem_rsp_rdata),
        .mem_rsp_error_i(mem_rsp_error),
        .instr_o        (instr)
    );

    ///////////
    // IFDec //
    ///////////
    ifdec ifdec (
        .instr_i          (instr),
        .dec_rvop_jal_o   (dec_rvop_jal),
        .dec_rvop_jalr_o  (dec_rvop_jalr),
        .dec_rvop_branch_o(dec_rvop_branch),
        .rs1_addr_o,
        .imm_o            (imm)
    );

    /////////
    // BPU //
    /////////
    wire [31:0] bpu_base = dec_rvop_jalr ? rs1_data_i : pc_cur;
    
    bpu bpu (
        .base_i       (bpu_base),
        .offset_i     (imm),
        .pred_taken_o (pred_taken),
        .pred_target_o(pred_target)
    );

    //////////
    // CTRL //
    //////////
    wire pred_valid = dec_rvop_jal && dec_rvop_jalr && dec_rvop_branch;

    ctrl ctrl (
        .pc_cur_i(pc_cur),

        .ready_i(ready_i),

        .pred_valid_i (pred_valid),
        .pred_taken_i (pred_taken),
        .pred_target_i(pred_target),

        .fb_valid_i,
        .fb_pc_seq_i,
        .fb_pred_taken_i,
        .fb_pred_target_i,
        .fb_actual_taken_i,
        .fb_actual_target_i,

        .pc_next_o(pc_next),

        .flush_o(flush),
        .stall_o(stall),

        .idu_flush_o,
        .idu_stall_o,
        .exu_flush_o,
        .exu_stall_o
    );

    ////////
    // PC //
    ////////
    pc pc (
        .clk_i,
        .rst_ni,
        .pc_next_i(pc_next),
        .pc_cur_o (pc_cur)
    );

    //////////////
    // Pipeline //
    //////////////
    wire pipe_lden = !stall;

    wire valid_d = !flush;

    dfflr #(
        .Width(1)
    ) valid_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (valid_d),
        .q_o   (valid_o)
    );

    dfflr #(
        .Width(32)
    ) instr_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (instr),
        .q_o   (instr_o)
    );

    dfflr #(
        .Width(32)
    ) pc_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (pc_cur),
        .q_o   (pc_o)
    );

    dfflr #(
        .Width(1)
    ) pred_taken_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (pred_taken),
        .q_o   (pred_taken_o)
    );

    dfflr #(
        .Width(32)
    ) pred_target_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (pred_target),
        .q_o   (pred_target_o)
    );

endmodule

