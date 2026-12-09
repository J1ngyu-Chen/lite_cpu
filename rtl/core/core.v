module core (
    input clk_i,
    input rst_ni
);


    //////////////////////////////////
    // IFU -> IDU: Pipeline Control //
    //////////////////////////////////
    wire        ifu_idu_flush;
    wire        ifu_idu_stall;

    //////////////////////////////////
    // IFU -> EXU: Pipeline Control //
    //////////////////////////////////
    wire        ifu_exu_flush;
    wire        ifu_exu_stall;

    /////////////////////////////////////////////
    // IFU -> EXU: Direct Register File Access //
    /////////////////////////////////////////////
    wire [4:0]  ifu_exu_rs1_addr;
    wire [31:0] ifu_exu_rs1_data;

    ////////////////
    // IFU -> IDU //
    ////////////////
    wire        ifu_idu_ready;
    wire        ifu_idu_valid;
    wire [31:0] ifu_idu_instr;
    wire [31:0] ifu_idu_pc;
    wire        ifu_idu_pred_taken;
    wire [31:0] ifu_idu_pred_target;

    ////////////////
    // IDU -> EXU //
    ////////////////
    wire        idu_exu_ready;
    wire        idu_exu_valid;
    wire [31:0] idu_exu_pc;
    wire        idu_exu_pred_taken;
    wire [31:0] idu_exu_pred_target;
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

    //////////////////////////
    // EXU -> IFU: Feedback //
    //////////////////////////
    wire        exu_ifu_fb_valid;
    wire [31:0] exu_ifu_fb_pc_seq;
    wire        exu_ifu_fb_pred_taken;
    wire [31:0] exu_ifu_fb_pred_target;
    wire        exu_ifu_fb_actual_taken;
    wire [31:0] exu_ifu_fb_actual_target;

    ifu ifu (
        .clk_i,
        .rst_ni,

        // IFU -> IDU: Pipeline control
        .idu_flush_o(ifu_idu_flush),
        .idu_stall_o(ifu_idu_stall),
        // IFU -> EXU: Pipeline control
        .exu_flush_o(ifu_exu_flush),
        .exu_stall_o(ifu_exu_stall),

        // IFU -> EXU: Direct register file access
        .rs1_addr_o      (ifu_exu_rs1_addr),
        .rs1_data_i      (ifu_exu_rs1_data),

        // IFU -> IDU: Main data output
        .ready_i         (ifu_idu_ready),
        .valid_o         (ifu_idu_valid),
        .instr_o         (ifu_idu_instr),
        .pc_o            (ifu_idu_pc),
        .pred_taken_o    (ifu_idu_pred_taken),
        .pred_target_o   (ifu_idu_pred_target),

        // EXU -> IFU: Feedback
        .fb_valid_i        (exu_ifu_fb_valid),
        .fb_pc_seq_i       (exu_ifu_fb_pc_seq),
        .fb_pred_taken_i   (exu_ifu_fb_pred_taken),
        .fb_pred_target_i  (exu_ifu_fb_pred_target),
        .fb_actual_taken_i (exu_ifu_fb_actual_taken),
        .fb_actual_target_i(exu_ifu_fb_actual_target)
    );

    idu idu (
        .clk_i,
        .rst_ni,

        // IFU -> IDU: Pipeline control
        .flush_i(ifu_exu_flush),
        .stall_i(ifu_exu_stall),

        // IFU -> IDU: Main data input
        .in_ready_o   (ifu_idu_ready),
        .in_valid_i   (ifu_idu_valid),
        .instr_i      (ifu_idu_instr),
        .pc_i         (ifu_idu_pc),
        .pred_taken_i (ifu_idu_pred_taken),
        .pred_target_i(ifu_idu_pred_target),

        // IDU -> EXU: Main data output
        .out_ready_i   (idu_exu_ready),
        .out_valid_o   (idu_exu_valid),
        .pc_o          (idu_exu_pc),
        .pred_taken_o  (idu_exu_pred_taken),
        .pred_target_o (idu_exu_pred_target),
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

        // IFU -> EXU: Direct register file access
        .rf_raddr_i(ifu_exu_rs1_addr),
        .rf_rdata_o(ifu_exu_rs1_data),

        // IDU -> EXU: Main data input
        .ready_o       (idu_exu_ready),
        .valid_i       (idu_exu_valid),
        .pc_i          (idu_exu_pc),
        .pred_taken_i  (idu_exu_pred_taken),
        .pred_target_i (idu_exu_pred_target),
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

        // EXU -> IFU: Feedback
        .fb_valid_o        (exu_ifu_fb_valid),
        .fb_pc_seq_o       (exu_ifu_fb_pc_seq),
        .fb_pred_taken_o   (exu_ifu_fb_pred_taken),
        .fb_pred_target_o  (exu_ifu_fb_pred_target),
        .fb_actual_taken_o (exu_ifu_fb_actual_taken),
        .fb_actual_target_o(exu_ifu_fb_actual_target)
    );
endmodule
