`include "../../define.svh"

module ifu (
    input logic clk,
    input logic rst_n,

    // Pipeline control
    output logic pipe_idu_flush,
    output logic pipe_exu_flush,
    output logic pipe_stall,

    // Memory interface
    input  logic        mem_req_ready,
    output logic        mem_req_valid,
    output logic [31:0] mem_req_addr,
    output logic        mem_rsp_ready,
    input  logic        mem_rsp_valid,
    input  logic [31:0] mem_rsp_rdata,
    input  logic        mem_rsp_error,

    // Direct register file access
    output logic [4:0]  rs1_addr,
    input  logic [31:0] rs1_data,

    // Pipeline output
    input  logic        out_ready,
    output logic        out_valid,
    output logic [31:0] out_instr,
    output logic [31:0] out_pc,
    output logic        out_pred_taken,
    output logic [31:0] out_pred_target,

    // Feedback
    input  logic        fb_valid,
    input  logic [31:0] fb_pc_seq,
    input  logic        fb_pred_taken,
    input  logic [31:0] fb_pred_target,
    input  logic        fb_actual_taken,
    input  logic [31:0] fb_actual_target
);
    logic        fetch_pc_ready;
    logic        fetch_instr_ready;
    logic        fetch_instr_valid;
    logic [31:0] instr;

    logic rvop_jal;
    logic rvop_jalr;
    logic rvop_branch;

    logic [31:0] imm;

    logic        pred_taken;
    logic [31:0] pred_target;

    logic [31:0] pc_next;

    logic pipe_ifu_flush;


    // Fetch
    assign fetch_instr_ready = rst_n && !pipe_stall && (out_ready || !out_valid);

    fetch fetch (
        .pc_ready(fetch_pc_ready),
        .pc(out_pc),

        .mem_req_valid(mem_req_valid),
        .mem_req_ready(mem_req_ready),
        .mem_req_addr (mem_req_addr),
        .mem_rsp_valid(mem_rsp_valid),
        .mem_rsp_ready(mem_rsp_ready),
        .mem_rsp_rdata(mem_rsp_rdata),
        .mem_rsp_error(mem_rsp_error),

        .instr_ready(fetch_instr_ready),
        .instr_valid(fetch_instr_valid),
        .instr
    );

    // IFDec
    ifdec ifdec (
        .instr,

        .rvop_jal,
        .rvop_jalr,
        .rvop_branch,
        .rs1_addr,
        .imm
    );

    // BPU
    wire [31:0] base = rvop_jalr ? rs1_data : out_pc;
    
    bpu bpu (
        .base,
        .offset(imm),

        .pred_taken,
        .pred_target
    );

    // CTRL
    wire pred_valid = rvop_jal && rvop_jalr && rvop_branch;

    ctrl ctrl (
        .fetch_pc_ready(fetch_pc_ready),

        .fb_valid,
        .fb_pc_seq,
        .fb_pred_taken,
        .fb_pred_target,
        .fb_actual_taken,
        .fb_actual_target,

        .pred_valid,
        .pred_taken,
        .pred_target,

        .pc(out_pc),
        .pc_next,

        .pipe_wait(!out_ready),

        .pipe_ifu_flush,
        .pipe_idu_flush,
        .pipe_exu_flush,
        
        .pipe_stall
    );

    // Pipeline
    wire pipe_ifu_le = !pipe_stall && fetch_instr_ready && fetch_instr_valid;

    wire out_valid_next = !pipe_ifu_flush && fetch_instr_valid;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= '0;

            out_instr <= '0;

            out_pc <= '0;

            out_pred_taken  <= '0;
            out_pred_target <= '0;
        end else if (pipe_ifu_le) begin
            out_valid <= out_valid_next;

            out_instr <= instr;

            out_pc <= pc_next;

            out_pred_taken  <= pred_taken;
            out_pred_target <= pred_target;            
        end
    end

endmodule

