module ctrl
  import config_pkg::*;
(
    input logic clk,
    input logic rst_n,

    // Fetch
    input  logic                     fetch_in_ready,
    output logic [PhysAddrWidth-1:0] fetch_in_pc,
    input  logic                     fetch_out_fire,

    // Feeedback
    input logic                     fb_valid,
    input logic [PhysAddrWidth-1:0] fb_pc_seq,    
    input logic                     fb_pred_taken,
    input logic [PhysAddrWidth-1:0] fb_pred_target,
    input logic                     fb_actual_taken,
    input logic [PhysAddrWidth-1:0] fb_actual_target,

    // Branch predict
    input logic                     pred_valid,
    input logic                     pred_taken,
    input logic [PhysAddrWidth-1:0] pred_target,

    // PC
    output logic [PhysAddrWidth-1:0] pc,

    // Pipeline
    input  logic pipe_wait,

    output logic pipe_ifu_flush,
    output logic pipe_ifu_stall,
    output logic pipe_idu_flush,
    output logic pipe_idu_stall,
    output logic pipe_exu_flush,
    output logic pipe_exu_stall
);
    wire mispredict = fb_valid && (
          (fb_pred_taken  == fb_actual_taken)
        ? (fb_pred_target != fb_actual_target)
        : '0);

    wire sel0 = (pc == '0) &&  fetch_out_fire;
    wire sel1 = mispredict &&  fb_actual_taken;
    wire sel2 = mispredict && !fb_actual_taken;
    wire sel3 = pred_valid &&  pred_taken;
    
    wire [31:0] pc_next = sel0 ? '0
                        : sel1 ? fb_actual_target
                        : sel2 ? fb_pc_seq
                        : sel3 ? pred_target
                        : pc + 'd4;

    assign fetch_in_pc = pc_next;

    assign pipe_ifu_flush = mispredict;
    assign pipe_ifu_stall = '0;
    assign pipe_idu_flush = mispredict;
    assign pipe_idu_stall = '0;
    assign pipe_exu_flush = '0;
    assign pipe_exu_stall = '0;

    // Program counter
    wire pc_le = fetch_in_ready || !pipe_wait;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= '0;
        end else if(pc_le) begin
            pc <= pc_next;          
        end
    end

endmodule


