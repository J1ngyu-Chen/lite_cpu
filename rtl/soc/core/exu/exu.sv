module exu
    import config_pkg::*;
(
    input logic clk,
    input logic rst_n,

    // Pipeline control
    input logic flush,
    input logic stall,

    // Direct register file access 
    input  logic [RegFileAddrWidth-1:0] rf_raddr,
    output logic [DataWidth-1:0]        rf_rdata,

    // Main data input
    output logic                        in_ready,
    input  logic                        in_valid,
    input  logic [PhysAddrWidth-1:0]    in_pc,
    input  logic                        in_pred_taken,
    input  logic [PhysAddrWidth-1:0]    in_pred_target,
    input  logic [DataWidth-1:0]        in_imm,
    input  logic [RegFileAddrWidth-1:0] in_rs1_addr,
    input  logic [RegFileAddrWidth-1:0] in_rs2_addr,
    input  logic                        in_rd_we,
    input  logic [RegFileAddrWidth-1:0] in_rd_addr,
    input  logic [1:0]                  in_fu_type,
    input  logic [AluOpWidth-1:0]       in_alu_op,
    input  logic                        in_alu_src1_sel,
    input  logic                        in_alu_src2_sel,
    input  logic [BruOpWidth-1:0]       in_bru_op,
    input  logic                        in_bru_base_sel,
    input  logic [LsuOpWidth-1:0]       in_lsu_op,

    // Feedback
    output logic                     fb_valid,
    output logic [PhysAddrWidth-1:0] fb_pc_seq,
    output logic                     fb_pred_taken,
    output logic [PhysAddrWidth-1:0] fb_pred_target,
    output logic                     fb_actual_taken,
    output logic [PhysAddrWidth-1:0] fb_actual_target,

    // Memory interface
    input  logic                     mem_req_ready,
    output logic                     mem_req_valid,
    output logic [PhysAddrWidth-1:0] mem_req_addr,
    output logic                     mem_req_we,
    output logic [DataWidth-1:0]     mem_req_wdata,
    output logic [DataBytes-1:0]     mem_req_wstrb,

    output logic                  mem_rsp_ready,
    input  logic                  mem_rsp_valid,
    input  logic [DataWidth-1:0]  mem_rsp_rdata,
    input  logic                  mem_rsp_error

`ifdef DEBUG
    ,
    output logic [PhysAddrWidth-1:0] debug_pc,
    output logic [DataWidth-1:0]     debug_regfile[0:31]
`endif
);

    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic [31:0] rd_data;
    logic [31:0] pc_seq;

    logic        regfile_we;

    logic [31:0] alu_rslt;

    logic        lsu_in_ready;
    logic        lsu_out_valid;
    logic [31:0] lsu_ldata;

    assign in_ready = rst_n && !stall && lsu_in_ready;

    wire lsu_in_valid  = !flush && in_valid && (in_fu_type == 'd2);
    wire lsu_out_ready = !stall;

    // Direct path
    wire [31:0] direct_path = in_imm;

    // ALU
    wire  [31:0] alu_src1 = (in_alu_src1_sel == 'd0) ? rs1_data : in_pc;
    wire  [31:0] alu_src2 = (in_alu_src2_sel == 'd0) ? rs2_data : in_imm;

    // BRU
    wire [31:0] bru_base = (in_bru_base_sel == 'd0) ? rs1_data : in_pc;

    assign fb_valid = (in_fu_type == 'd1);
    assign fb_pc_seq = pc_seq;
    assign fb_pred_taken = in_pred_taken;
    assign fb_pred_target = in_pred_target;

    // Register file
    always_comb begin
        unique case (in_fu_type)
            'd0:     regfile_we = !flush && in_valid && in_rd_we;
            'd1:     regfile_we = !flush && in_valid && in_rd_we;
            'd2:     regfile_we = !flush && in_valid && in_rd_we && lsu_out_ready && lsu_out_valid;
            'd3:     regfile_we = !flush && in_valid && in_rd_we;
            default: regfile_we = 'X;
        endcase
    end

    // Arbiter of write back data
    always_comb begin
        unique case (in_fu_type)
            'd0: rd_data = alu_rslt;
            'd1: rd_data = pc_seq;
            'd2: rd_data = lsu_ldata;
            'd3: rd_data = direct_path;
            default: rd_data = 'X;
        endcase
    end

`ifdef DEBUG
    assign debug_pc = in_pc;
`endif

    // Register file
    regfile regfile (
        .clk,
        .rst_n,
        .we        (regfile_we),
        .waddr     (in_rd_addr),
        .wdata     (rd_data),
        .raddr1    (in_rs1_addr),
        .rdata1    (rs1_data),
        .raddr2    (in_rs2_addr),
        .rdata2    (rs2_data),
        .raddr_spec(rf_raddr),
        .rdata_spec(rf_rdata)

`ifdef DEBUG
        ,
        .debug_regfile(debug_regfile)
`endif
    );

    // ALU
    alu alu (
        .op  (in_alu_op),
        .src1(alu_src1),
        .src2(alu_src2),
        .rslt(alu_rslt)
    );

    // BRU
    bru bru (
        .op    (in_bru_op),
        .cmp1  (rs1_data),
        .cmp2  (rs2_data),
        .pc    (in_pc),
        .base  (bru_base),
        .offset(in_imm),
        .pc_seq(pc_seq),
        .taken (fb_actual_taken),
        .target(fb_actual_target)
    );

    // LSU
    lsu lsu (
        .flush(flush),
        .stall(stall),

        .in_ready (lsu_in_ready),
        .in_valid (lsu_in_valid),
        .in_op    (in_lsu_op),
        .in_base  (rs1_data),
        .in_offset(in_imm),
        .in_sdata (rs2_data),

        .out_ready(lsu_out_ready),
        .out_valid(lsu_out_valid),
        .out_ldata(lsu_ldata),
        
        .mem_req_ready,
        .mem_req_valid,
        .mem_req_addr,
        .mem_req_we,
        .mem_req_wdata,
        .mem_req_wstrb,
        .mem_rsp_valid,
        .mem_rsp_ready,
        .mem_rsp_rdata,
        .mem_rsp_error
    );
    
endmodule
