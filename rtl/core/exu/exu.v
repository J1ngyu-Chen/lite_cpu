module exu(
    input clk_i,
    input rst_ni,

    input [4:0] rs1_addr_i,
    input [4:0] rs2_addr_i,
    
    input [31:0] imm_i, pc_i,

    input       rd_wen_i,
    input [4:0] rd_addr_i,

    input [1:0] fu_type_i,

    input        alu_req_valid_i,
    input  [3:0] alu_op_i,
    input  [1:0] alu_src1_sel_i,
    input  [1:0] alu_src2_sel_i,

    input        bru_req_valid_i,
    input  [2:0] bru_op_i,
    input        bru_base_sel_i,

    input        lsu_req_valid_i,
    input  [3:0] lsu_op_i,

    output [31:0] pc_seq,
    output        branch_taken,
    output [31:0] branch_target,

    input  [4:0]  rf_spec_raddr_i,
    output [31:0] rf_spec_rdata_o
);

    wire [31:0] rs1_data, rs2_data, rd_data;

    wire alu_rsp_valid;
    wire bru_rsp_valid;
    wire lsu_rsp_valid;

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
        .raddr_spec_i(rf_spec_raddr_i),
        .rdata_spec_o(rf_spec_rdata_o)
    );

    wire        alu_src1_sel_pc  = alu_src1_sel_i == 'd1;
    wire [31:0] alu_src1         = alu_src1_sel_pc  ? pc_i : rs1_data;

    wire        alu_src2_sel_imm = alu_src2_sel_i == 'd1;
    wire [31:0] alu_src2         = alu_src2_sel_imm ? imm_i : rs2_data;

    wire [31:0] alu_rslt;

    alu alu (
        .valid_i(alu_req_valid_i),
        .op_i   (alu_op_i),
        .src1_i (alu_src1),
        .src2_i (alu_src2),
        .valid_o(alu_rsp_valid),
        .rslt_o (alu_rslt)
    );


    wire        bru_base_sel_pc = bru_base_sel_i == 'd1;
    wire [31:0] bru_base        = bru_base_sel_pc  ? pc_i : rs1_data;


    wire [31:0] bru_pc_seq;
    wire        bru_taken;
    wire [31:0] bru_target;

    bru bru (
        .valid_i (bru_req_valid_i),
        .op_i    (bru_op_i),
        .cmp1_i  (rs1_data),
        .cmp2_i  (rs2_data),
        .pc_i,
        .base_i  (bru_base),
        .offset_i(imm_i),
        .valid_o (bru_rsp_valid),
        .pc_seq_o(pc_seq),
        .taken_o (branch_taken),
        .target_o(branch_target)
    );



    wire [31:0] lsu_ldata;

    lsu lsu (
        .clk_i,
        .rst_ni,
        .valid_i        (lsu_req_valid_i),
        .op_i           (lsu_op_i),
        .base_i         (rs1_data),
        .offset_i       (imm_i),
        .sdata_i        (rs2_data),
        .valid_o        (lsu_rsp_valid),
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

    wire [31:0] direct_path = imm_i;

    assign rd_data = alu_rsp_valid ? alu_rslt:
                     bru_rsp_valid ? bru_pc_seq:
                     lsu_rsp_valid ? lsu_ldata:
                     direct_valid  ? direct_path:
                                     'd0;
endmodule
