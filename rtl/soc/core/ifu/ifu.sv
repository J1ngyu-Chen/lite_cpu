module ifu
  import config_pkg::*;
(
    input logic clk,
    input logic rst_n,

    // Pipeline control
    output logic pipe_idu_flush,
    output logic pipe_idu_stall,
    output logic pipe_exu_flush,
    output logic pipe_exu_stall,

    // Memory interface
    input  logic                     mem_req_ready,
    output logic                     mem_req_valid,
    output logic [PhysAddrWidth-1:0] mem_req_addr,
    output logic                     mem_rsp_ready,
    input  logic                     mem_rsp_valid,
    input  logic [InstrWidth-1:0]    mem_rsp_rdata,
    input  logic                     mem_rsp_error,

    // Direct register file access
    output logic [RegFileAddrWidth-1:0] rs1_addr,
    input  logic [DataWidth-1:0]        rs1_data,

    // Pipeline output
    input  logic                     out_ready,
    output logic                     out_valid,
    output logic [InstrWidth-1:0]    out_instr,
    output logic [PhysAddrWidth-1:0] out_pc,
    output logic                     out_pred_taken,
    output logic [PhysAddrWidth-1:0] out_pred_target,

    // Feedback
    input  logic                     fb_valid,
    input  logic [PhysAddrWidth-1:0] fb_pc_seq,
    input  logic                     fb_pred_taken,
    input  logic [PhysAddrWidth-1:0] fb_pred_target,
    input  logic                     fb_actual_taken,
    input  logic [PhysAddrWidth-1:0] fb_actual_target
);

    logic pipe_ifu_flush;
    logic pipe_ifu_stall;

    logic                     fetch_in_ready;
    logic [PhysAddrWidth-1:0] fetch_in_pc;
    logic                     fetch_out_ready;
    logic                     fetch_out_valid;
    logic                     fetch_out_fire;
    
    logic [InstrWidth-1:0] instr;

    logic [PhysAddrWidth-1:0] bpu_base;

    logic rvop_jal;
    logic rvop_jalr;
    logic rvop_branch;

    logic [PhysAddrWidth-1:0] pc;

    logic [DataWidth-1:0] imm;

    logic                     pred_valid;
    logic                     pred_taken;
    logic [PhysAddrWidth-1:0] pred_target;

    logic pipe_ifu_le;
    logic out_valid_next;

    // Handshake
    assign out_valid_next = !pipe_ifu_flush && fetch_out_valid;

    assign pred_valid = rvop_jal && rvop_jalr && rvop_branch;

    // Fetch
    assign fetch_out_ready = rst_n && !pipe_ifu_stall && (out_ready || !out_valid);
    assign fetch_out_fire  = fetch_out_ready && fetch_out_valid;

    // BPU
    assign bpu_base = rvop_jalr ? rs1_data : out_pc;

    // Pipeline control
    assign pipe_ifu_le = !pipe_ifu_stall && fetch_out_ready && fetch_out_valid;

    fetch fetch (
        .in_ready(fetch_in_ready),
        .in_pc   (fetch_in_pc),

        .mem_req_valid(mem_req_valid),
        .mem_req_ready(mem_req_ready),
        .mem_req_addr (mem_req_addr),
        .mem_rsp_valid(mem_rsp_valid),
        .mem_rsp_ready(mem_rsp_ready),
        .mem_rsp_rdata(mem_rsp_rdata),
        .mem_rsp_error(mem_rsp_error),

        .out_ready(fetch_out_ready),
        .out_valid(fetch_out_valid),
        .out_instr(instr)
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
    
    bpu bpu (
        .base  (bpu_base),
        .offset(imm),

        .pred_taken (pred_taken),
        .pred_target(pred_target)
    );

    // CTRL
    ctrl ctrl (
        .clk,
        .rst_n,

        .fetch_in_ready  (fetch_in_ready),
        .fetch_in_pc     (fetch_in_pc),
        .fetch_out_fire  (fetch_out_fire),

        .fb_valid        (fb_valid),
        .fb_pc_seq       (fb_pc_seq),
        .fb_pred_taken   (fb_pred_taken),
        .fb_pred_target  (fb_pred_target),
        .fb_actual_taken (fb_actual_taken),
        .fb_actual_target(fb_actual_target),

        .pred_valid      (pred_valid),
        .pred_taken      (pred_taken),
        .pred_target     (pred_target),

        .pc              (pc),
        
        .pipe_wait       (!out_ready),
        .pipe_ifu_flush  (pipe_ifu_flush),
        .pipe_ifu_stall  (pipe_ifu_stall),
        .pipe_idu_flush  (pipe_idu_flush),
        .pipe_idu_stall  (pipe_idu_stall),
        .pipe_exu_flush  (pipe_exu_flush),
        .pipe_exu_stall  (pipe_exu_stall)
    );

    // Pipeline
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

            out_pc <= pc;

            out_pred_taken  <= pred_taken;
            out_pred_target <= pred_target;            
        end
    end

endmodule

