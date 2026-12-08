`include "../../define.vh"

module ctrl(
    input  [31:0] pc_cur_i,

    input         pred_valid_i,
    input         pred_taken_i,
    input  [31:0] pred_target_i,

    input         fb_valid_i,
    input  [31:0] fb_pc_seq_i,    
    input         fb_pred_taken_i,
    input  [31:0] fb_pred_target_i,
    input         fb_actual_taken_i,
    input  [31:0] fb_actual_target_i,

    output [31:0] pc_next_o,

    output ifu_flush_o,
    output ifu_stall_o,
    output idu_flush_o,
    output idu_stall_o,
    output exu_flush_o,
    output exu_stall_o

);

    wire mispredict = fb_valid_i && (
        (fb_pred_taken_i  == fb_actual_taken_i)  ?
        (fb_pred_target_i != fb_actual_target_i) :
        '0
    );

    wire sel0 = mispredict   &&  fb_actual_taken_i;
    wire sel1 = mispredict   && !fb_actual_taken_i;
    wire sel2 = pred_valid_i && pred_taken_i;
    
    assign pc_next_o = sel0 ? fb_actual_target_i:
                       sel1 ? fb_pc_seq_i:
                       sel2 ? pred_target_i:
                              pc_cur_i + 4;

    assign ifu_flush_o = mispredict;
    assign ifu_stall_o = '0;
    assign idu_flush_o = mispredict;
    assign idu_stall_o = '0;
    assign exu_flush_o = '0;
    assign exu_stall_o = '0;

endmodule


