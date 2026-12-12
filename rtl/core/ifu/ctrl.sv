`include "../../define.svh"

module ctrl(
    input logic fetch_pc_ready,

    // Feeedback
    input logic        fb_valid,
    input logic [31:0] fb_pc_seq,    
    input logic        fb_pred_taken,
    input logic [31:0] fb_pred_target,
    input logic        fb_actual_taken,
    input logic [31:0] fb_actual_target,

    // Branch predict
    input logic        pred_valid,
    input logic        pred_taken,
    input logic [31:0] pred_target,

    // PC
    input  logic [31:0] pc,
    output logic [31:0] pc_next,

    // Pipeline
    input  logic pipe_wait,

    output logic pipe_ifu_flush,
    output logic pipe_idu_flush,
    output logic pipe_exu_flush,

    output logic pipe_stall
);

    wire mispredict = fb_valid && (
          (fb_pred_taken  == fb_actual_taken)
        ? (fb_pred_target != fb_actual_target)
        : '0);

    wire sel0 = pipe_wait  && !fetch_pc_ready;
    wire sel1 = mispredict &&  fb_actual_taken;
    wire sel2 = mispredict && !fb_actual_taken;
    wire sel3 = pred_valid &&  pred_taken;
    
    assign pc_next = sel0 ? pc
                   : sel1 ? fb_actual_target
                   : sel2 ? fb_pc_seq
                   : sel3 ? pred_target
                   : pc + 'd4;

    assign pipe_ifu_flush  = mispredict;
    assign pipe_idu_flush  = mispredict;
    assign pipe_exu_flush  = '0;

    assign pipe_stall = '0;

endmodule


