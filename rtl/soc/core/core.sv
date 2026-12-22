module core 
    import config_pkg::*;
(
    input clk,
    input rst_n,

    // I-Memory interface
    input  logic                     imem_req_ready,
    output logic                     imem_req_valid,
    output logic [PhysAddrWidth-1:0] imem_req_addr,

    output logic                     imem_rsp_ready,
    input  logic                     imem_rsp_valid,
    input  logic [InstrWidth-1:0]    imem_rsp_rdata,
    input  logic                     imem_rsp_error, 

    // D-Memory interface
    input  logic                     dmem_req_ready,
    output logic                     dmem_req_valid,
    output logic [PhysAddrWidth-1:0] dmem_req_addr,
    output logic                     dmem_req_we,
    output logic [DataWidth-1:0]     dmem_req_wdata,
    output logic [DataBytes-1:0]     dmem_req_wstrb,

    input  logic                     dmem_rsp_valid,
    output logic                     dmem_rsp_ready,
    input  logic [DataWidth-1:0]     dmem_rsp_rdata,
    input  logic                     dmem_rsp_error

`ifdef DEBUG
    ,
    output logic [PhysAddrWidth-1:0] debug_pc,
    output logic [DataWidth-1:0]     debug_regfile[0:31]
`endif
);

    // IFU -> IDU: Pipeline control
    logic ifu_idu__flush;
    logic ifu_idu__stall;

    // IFU -> EXU: Pipeline control
    logic ifu_exu__flush;
    logic ifu_exu__stall;

    /////////////////////////////////////////////
    // IFU -> EXU: Direct Register File Access //
    /////////////////////////////////////////////
    logic [RegFileAddrWidth-1:0] ifu_exu__rs1_addr;
    logic [DataWidth-1:0]        ifu_exu__rs1_data;

    ////////////////
    // IFU -> IDU //
    ////////////////
    logic        ifu_idu__ready;
    logic        ifu_idu__valid;

    logic [InstrWidth-1:0] ifu_idu__instr;
    
    logic [PhysAddrWidth-1:0] ifu_idu__pc;
    logic                     ifu_idu__pred_taken;
    logic [PhysAddrWidth-1:0] ifu_idu__pred_target;

    ////////////////
    // IDU -> EXU //
    ////////////////
    logic        idu_exu__ready;
    logic        idu_exu__valid;

    logic [PhysAddrWidth-1:0] idu_exu__pc;
    logic                     idu_exu__pred_taken;
    logic [PhysAddrWidth-1:0] idu_exu__pred_target;

    logic [RegFileAddrWidth-1:0] idu_exu__rs1_addr;
    logic [RegFileAddrWidth-1:0] idu_exu__rs2_addr;

    logic [DataWidth-1:0] idu_exu__imm;

    logic                        idu_exu__rd_we;
    logic [RegFileAddrWidth-1:0] idu_exu__rd_addr;

    logic [1:0]  idu_exu__fu_type;

    logic [3:0]  idu_exu__alu_op;
    logic        idu_exu__alu_src1_sel;
    logic        idu_exu__alu_src2_sel;

    logic [2:0]  idu_exu__bru_op;
    logic        idu_exu__bru_base_sel;

    logic [3:0]  idu_exu__lsu_op;

    //////////////////////////
    // EXU -> IFU: Feedback //
    //////////////////////////
    logic                     exu_ifu__fb_valid;
    logic [PhysAddrWidth-1:0] exu_ifu__fb_pc_seq;
    logic                     exu_ifu__fb_pred_taken;
    logic [PhysAddrWidth-1:0] exu_ifu__fb_pred_target;
    logic                     exu_ifu__fb_actual_taken;
    logic [PhysAddrWidth-1:0] exu_ifu__fb_actual_target;

    ifu ifu (
        .clk,
        .rst_n,

        // IFU -> IDU: Pipeline control
        .pipe_idu_flush(ifu_idu__flush),
        .pipe_idu_stall(ifu_idu__stall),
        .pipe_exu_flush(ifu_exu__flush),
        .pipe_exu_stall(ifu_exu__stall),

        // Memory interface
        .mem_req_ready(imem_req_ready),
        .mem_req_valid(imem_req_valid),
        .mem_req_addr (imem_req_addr),
        .mem_rsp_ready(imem_rsp_ready),
        .mem_rsp_valid(imem_rsp_valid),
        .mem_rsp_rdata(imem_rsp_rdata),
        .mem_rsp_error(imem_rsp_error),

        // IFU -> EXU: Direct register file access
        .rs1_addr(ifu_exu__rs1_addr),
        .rs1_data(ifu_exu__rs1_data),

        // IFU -> IDU: Main data output
        .out_ready      (ifu_idu__ready),
        .out_valid      (ifu_idu__valid),

        .out_instr      (ifu_idu__instr),

        .out_pc         (ifu_idu__pc),
        .out_pred_taken (ifu_idu__pred_taken),
        .out_pred_target(ifu_idu__pred_target),

        // EXU -> IFU: Feedback
        .fb_valid        (exu_ifu__fb_valid),
        .fb_pc_seq       (exu_ifu__fb_pc_seq),
        .fb_pred_taken   (exu_ifu__fb_pred_taken),
        .fb_pred_target  (exu_ifu__fb_pred_target),
        .fb_actual_taken (exu_ifu__fb_actual_taken),
        .fb_actual_target(exu_ifu__fb_actual_target)
    );

    idu idu (
        .clk,
        .rst_n,

        // IFU -> IDU: Pipeline control
        .flush(ifu_idu__flush),
        .stall(ifu_idu__stall),

        // IFU -> IDU: Main data input
        .in_ready      (ifu_idu__ready),
        .in_valid      (ifu_idu__valid),

        .in_instr      (ifu_idu__instr),

        .in_pc         (ifu_idu__pc),
        .in_pred_taken (ifu_idu__pred_taken),
        .in_pred_target(ifu_idu__pred_target),

        // IDU -> EXU: Main data output
        .out_ready       (idu_exu__ready),
        .out_valid       (idu_exu__valid),

        .out_pc          (idu_exu__pc),
        .out_pred_taken  (idu_exu__pred_taken),
        .out_pred_target (idu_exu__pred_target),

        .out_rs1_addr    (idu_exu__rs1_addr),
        .out_rs2_addr    (idu_exu__rs2_addr),

        .out_imm         (idu_exu__imm),

        .out_rd_we       (idu_exu__rd_we),
        .out_rd_addr     (idu_exu__rd_addr),

        .out_fu_type     (idu_exu__fu_type),

        .out_alu_op      (idu_exu__alu_op),
        .out_alu_src1_sel(idu_exu__alu_src1_sel),
        .out_alu_src2_sel(idu_exu__alu_src2_sel),

        .out_bru_op      (idu_exu__bru_op),
        .out_bru_base_sel(idu_exu__bru_base_sel),

        .out_lsu_op      (idu_exu__lsu_op)
    );

    exu exu (
        .clk,
        .rst_n,
        .flush(ifu_exu__flush),
        .stall(ifu_exu__stall),

        // IFU -> EXU: Direct register file access
        .rf_raddr(ifu_exu__rs1_addr),
        .rf_rdata(ifu_exu__rs1_data),

        // IDU -> EXU: Main data input
        .in_ready       (idu_exu__ready),
        .in_valid       (idu_exu__valid),
        .in_pc          (idu_exu__pc),
        .in_pred_taken  (idu_exu__pred_taken),
        .in_pred_target (idu_exu__pred_target),

        .in_rs1_addr    (idu_exu__rs1_addr),
        .in_rs2_addr    (idu_exu__rs2_addr),

        .in_imm         (idu_exu__imm),

        .in_rd_we       (idu_exu__rd_we),
        .in_rd_addr     (idu_exu__rd_addr),

        .in_fu_type     (idu_exu__fu_type),

        .in_alu_op      (idu_exu__alu_op),
        .in_alu_src1_sel(idu_exu__alu_src1_sel),
        .in_alu_src2_sel(idu_exu__alu_src2_sel),

        .in_bru_op      (idu_exu__bru_op),
        .in_bru_base_sel(idu_exu__bru_base_sel),

        .in_lsu_op      (idu_exu__lsu_op),

        // EXU -> IFU: Feedback
        .fb_valid        (exu_ifu__fb_valid),
        .fb_pc_seq       (exu_ifu__fb_pc_seq),
        .fb_pred_taken   (exu_ifu__fb_pred_taken),
        .fb_pred_target  (exu_ifu__fb_pred_target),
        .fb_actual_taken (exu_ifu__fb_actual_taken),
        .fb_actual_target(exu_ifu__fb_actual_target),

        // Memory interface
        .mem_req_ready(dmem_req_ready),
        .mem_req_valid(dmem_req_valid),
        .mem_req_addr (dmem_req_addr),
        .mem_req_we   (dmem_req_we),
        .mem_req_wdata(dmem_req_wdata),
        .mem_req_wstrb(dmem_req_wstrb),

        .mem_rsp_ready(dmem_rsp_ready),
        .mem_rsp_valid(dmem_rsp_valid),
        .mem_rsp_rdata(dmem_rsp_rdata),
        .mem_rsp_error(dmem_rsp_error)

`ifdef DEBUG
        ,
        .debug_pc     (debug_pc),
        .debug_regfile(debug_regfile)
`endif
    );
endmodule
