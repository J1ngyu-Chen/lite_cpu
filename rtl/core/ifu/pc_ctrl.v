`include "../../define.vh"

module pc_ctrl(
    input         pred_taken_i,
    input  [31:0] pred_target_i,

    input         exu_valid_i,
    input         exu_branch_taken_i,
    input  [31:0] exu_branch_target_i,
    input  [31:0] exu_pc_seq_i,
    input         exu_pred_taken_i,
    input  [31:0] exu_pred_target_i,

    input  [31:0] pc_cur,
    output [31:0] pc_next
);

    wire mispredict = (exu_pred_taken_i  == exu_branch_taken_i) ?
                      '1 :
                      (exu_pred_target_i != exu_branch_target_i);

    wire mispredict_valid = mispredict && exu_valid_i;

    wire sel0 = mispredict_valid &&  exu_branch_taken_i;
    wire sel1 = mispredict_valid && !exu_branch_taken_i;
    wire sel2 = pred_taken_i;
    
    assign pc_next = sel0 ? exu_branch_target_i:
                     sel1 ? exu_pc_seq_i:
                     sel2 ? pred_target_i:
                            pc_cur + 4;

endmodule


