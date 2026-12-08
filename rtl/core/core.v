module core (
    input clk_i,
    input rst_ni
);

    wire ifu_idu_flush;
    wire ifu_idu_stall;
    wire ifu_exu_flush;
    wire ifu_exu_stall;

    wire        ifu_idu_ready;
    wire        ifu_idu_valid;
    wire [31:0] ifu_idu_instr;
    wire [31:0] ifu_idu_pc;
    wire        ifu_idu_pred_taken;
    wire [31:0] ifu_idu_pred_target;

    wire        idu_exu_ready;
    wire        idu_exu_valid;
    wire [31:0] idu_exu_pc;
    wire [31:0] idu_exu_imm;
    wire [4:0]  idu_exu_rs1_addr;
    wire [4:0]  idu_exu_rs2_addr;
    wire        idu_exu_rd_wen;
    wire [4:0]  idu_exu_rd_addr;
    wire [1:0]  idu_exu_fu_type;
    wire [3:0]  idu_exu_alu_op;
    wire        idu_exu_alu_src1_sel;
    wire        idu_exu_alu_src2_sel;
    wire [2:0]  idu_exu_bru_op;
    wire        idu_exu_bru_base_sel;
    wire [2:0]  idu_exu_lsu_op;


    wire [4:0]  ifu_exu_rs1_addr;
    wire [31:0] ifu_exu_rs1_data;

    wire        exu_ifu_fb_valid;
    wire [31:0] exu_ifu_fb_pc_seq;
    wire        exu_ifu_fb_pred_taken;
    wire [31:0] exu_ifu_fb_pred_target;
    wire        exu_ifu_fb_actual_taken;
    wire [31:0] exu_ifu_fb_actual_target;

    ifu ifu (
        .clk_i,
        .rst_ni,

        .idu_flush_o(ifu_idu_flush),
        .idu_stall_o(ifu_idu_stall),
        .exu_flush_o(ifu_exu_flush),
        .exu_stall_o(ifu_exu_stall),

        .fb_valid_i      (fb_valid_i),

        .fb_pc_seq_i       (exu_ifu_fb_pc_seq),
        .fb_pred_taken_i   (exu_ifu_fb_pred_taken),
        .fb_pred_target_i  (exu_ifu_fb_pred_target),
        .fb_actual_taken_i (exu_ifu_fb_actual_taken),
        .fb_actual_target_i(exu_ifu_fb_actual_target),

        .rs1_addr_o      (ifu_exu_rs1_addr),
        .rs1_data_i      (ifu_exu_rs1_data),

        .idu_ready_i         (ifu_idu_ready),
        .idu_valid_o         (ifu_idu_valid),
        .idu_instr_o         (ifu_idu_instr),
        .idu_pc_o            (ifu_idu_pc),
        .idu_pred_taken_o    (ifu_idu_pred_taken),
        .idu_pred_target_o   (ifu_idu_pred_target)
    );

    idu idu (
        .clk_i,
        .rst_ni,
        .flush_i(ifu_exu_flush),
        .stall_i(ifu_exu_stall),

        .req_ready_o   (ifu_idu_ready),
        .req_valid_i   (ifu_idu_valid),
        .instr_i       (ifu_idu_instr),
        .pc_i          (ifu_idu_pc),
        .rsp_ready_i   (idu_exu_ready),
        .rsp_valid_o   (idu_exu_valid),
        .pc_o          (idu_exu_pc),
        .imm_o         (idu_exu_imm),
        .rs1_addr_o    (idu_exu_rs1_addr),
        .rs2_addr_o    (idu_exu_rs2_addr),
        .rd_wen_o      (idu_exu_rd_wen),
        .rd_addr_o     (idu_exu_rd_addr),
        .fu_type_o     (idu_exu_fu_type),
        .alu_op_o      (idu_exu_alu_op),
        .alu_src1_sel_o(idu_exu_alu_src1_sel),
        .alu_src2_sel_o(idu_exu_alu_src2_sel),
        .bru_op_o      (idu_exu_bru_op),
        .bru_base_sel_o(idu_exu_bru_base_sel),
        .lsu_op_o      (idu_exu_lsu_op)
    );

    exu exu (
        .clk_i,
        .rst_ni,
        .flush_i(ifu_exu_flush),
        .stall_i(ifu_exu_stall),

        // IDU -> EXU
        .req_ready_o   (idu_exu_ready),
        .req_valid_i   (idu_exu_valid),
        .pc_i          (idu_exu_pc),
        .imm_i         (idu_exu_imm),

        .rs1_addr_i    (idu_exu_rs1_addr),
        .rs2_addr_i    (idu_exu_rs2_addr),
        .rd_wen_i      (idu_exu_rd_wen),
        .rd_addr_i     (idu_exu_rd_addr),

        .fu_type_i     (idu_exu_fu_type),
        .alu_op_i      (idu_exu_alu_op),
        .alu_src1_sel_i(idu_exu_alu_src1_sel),
        .alu_src2_sel_i(idu_exu_alu_src2_sel),
        .bru_op_i      (idu_exu_bru_op),
        .bru_base_sel_i(idu_exu_bru_base_sel),
        .lsu_op_i      (idu_exu_lsu_op),
        
        // IFU -> EXU: Direct register file access
        .rf_raddr_i(ifu_exu_rs1_addr),
        .rf_rdata_o(ifu_exu_rs1_data),

        // EXU -> IFU
        .ifu_req_valid_o    (exu_ifu_req_valid),
        .ifu_pc_seq_o       (exu_ifu_pc_seq),
        .ifu_pred_taken_o   (exu_ifu_pred_taken),
        .ifu_pred_target_o  (exu_ifu_pred_target),
        .ifu_actual_taken_o (exu_ifu_actual_taken),
        .ifu_actual_target_o(exu_ifu_actual_target)
    );
endmodule
