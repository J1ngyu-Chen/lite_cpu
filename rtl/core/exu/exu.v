module exu(
    input clk_i,
    input rst_ni,

    // Pipeline control
    input flush_i,
    input stall_i,

    // Instruction information
    output       req_ready_o,
    input        req_valid_i,
    input [31:0] pc_i,
    input        pred_taken_i,
    input [31:0] pred_target_i,
    input [31:0] imm_i,
    input [4:0]  rs1_addr_i,
    input [4:0]  rs2_addr_i,
    input        rd_wen_i,
    input [4:0]  rd_addr_i,
    input [1:0]  fu_type_i,
    input [3:0]  alu_op_i,
    input        alu_src1_sel_i,
    input        alu_src2_sel_i,
    input [2:0]  bru_op_i,
    input        bru_base_sel_i,
    input [3:0]  lsu_op_i,

    // Direct register file access 
    input  [4:0]  rf_raddr_i,
    output [31:0] rf_rdata_o,

    // Self -> IFU
    output        ifu_req_valid_o,
    output [31:0] ifu_pc_seq_o,
    output        ifu_pred_taken_o,
    output [31:0] ifu_pred_target_o,
    output        ifu_actual_taken_o,
    output [31:0] ifu_actual_target_o

);

    wire [31:0] rs1_data, rs2_data, rd_data;
    wire [31:0] pc_seq;
    
    assign ifu_pred_taken_o = pred_taken_i;
    assign ifu_pred_target_o = pred_target_i;
    assign ifu_pc_seq_o = pc_seq;

    ///////////////////
    // Register File //
    ///////////////////
    regfile regfile (
        .clk_i,
        .rst_ni,
        .wen_i       (rd_wen_i),
        .waddr_i     (rd_addr_i),
        .wdata_i     (rd_data),
        .raddr1_i    (rs1_addr_i),
        .rdata1_o    (rs1_data),
        .raddr2_i    (rs2_addr_i),
        .rdata2_o    (rs2_data),
        .raddr_spec_i(rf_raddr_i),
        .rdata_spec_o(rf_rdata_o)
    );

    /////////
    // ALU //
    /////////
    wire [31:0] alu_src1 = (alu_src1_sel_i == 'd0) ? rs1_data : pc_i;
    wire [31:0] alu_src2 = (alu_src2_sel_i == 'd0) ? rs2_data : imm_i;
    wire [31:0] alu_rslt;

    alu alu (
        .op_i   (alu_op_i),
        .src1_i (alu_src1),
        .src2_i (alu_src2),
        .rslt_o (alu_rslt)
    );

    /////////
    // BRU //
    /////////
    wire [31:0] bru_base = (bru_base_sel_i == 'd0) ? rs1_data : pc_i;

    bru bru (
        .op_i    (bru_op_i),
        .cmp1_i  (rs1_data),
        .cmp2_i  (rs2_data),
        .pc_i    (pc_i),
        .base_i  (bru_base),
        .offset_i(imm_i),
        .pc_seq_o(pc_seq),
        .taken_o (ifu_actual_taken_o),
        .target_o(ifu_actual_target_o)
    );

    assign ifu_req_valid_o = fu_type_i == 'd1;
    assign ifu_pc_seq_o = pc_seq;

    /////////
    // LSU //
    /////////
    wire lsu_req_valid = req_valid_i && (fu_type_i == 'd2);
    wire [31:0] lsu_ldata;

    lsu lsu (
        .clk_i,
        .rst_ni,
        .req_valid_i    (lsu_req_valid),
        .op_i           (lsu_op_i),
        .base_i         (rs1_data),
        .offset_i       (imm_i),
        .sdata_i        (rs2_data),
        .rsp_valid_o    (lsu_rsp_valid),
        .ldata_o        (lsu_ldata),
        .mem_req_ready_i(lsu_mem_req_ready),
        .mem_req_valid_o(lsu_mem_req_valid),
        .mem_req_addr_o (lsu_mem_req_addr),
        .mem_req_wen_o  (lsu_mem_req_write),
        .mem_req_wdata_o(lsu_mem_req_wdata),
        .mem_req_wstrb_o(lsu_mem_req_wstrb),
        .mem_rsp_valid_i(lsu_mem_rsp_valid),
        .mem_rsp_ready_o(lsu_mem_rsp_ready),
        .mem_rsp_rdata_i(lsu_mem_rsp_rdata),
        .mem_rsp_error_i(lsu_mem_rsp_error)
    );

    /////////////////
    // Direct Path //
    /////////////////
    wire [31:0] direct_path = imm_i;

    ////////////////////////////////
    // Arbiter of Write Back Data //
    ////////////////////////////////

    assign rd_data = fu_type_i == 'd0 ? alu_rslt  :
                     fu_type_i == 'd1 ? pc_seq    :
                     fu_type_i == 'd2 ? lsu_ldata : direct_path;
endmodule
