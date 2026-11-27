module exu(
    input clk,
    input rst_n,

    input [31:0] imm, pc,
    
    
    input [4:0] rs1_addr,
    input [4:0] rs2_addr,

    input       rd_wen,
    input [4:0] rd_addr,

    input  [3:0] alu_op,
    input  [1:0] alu_src1_sel,
    input  [1:0] alu_src2_sel,

    input  [2:0] bru_op,
    input        bru_cmp_src1_sel,
    input        bru_cmp_src2_sel,
    input        bru_br_base_sel,
    input        bru_br_offset_sel,

    input [3:0] lsu_op,
    input       lsu_base_sel,
    input       lsu_offset_sel,
    input       lsu_sdata_sel
);
    wire [31:0] rs1_data, rs2_data;

    regfile regfile (
        clk,
        rst_n,
        wen,
        waddr,
        wdata,
        rs1_addr,
        rs1_data,
        rs2_addr,
        rs2_data
    );

    wire        alu_src1_sel_rs1 = alu_src1_sel == 'd1;
    wire        alu_src1_sel_pc  = alu_src1_sel == 'd2;
    wire [31:0] alu_src1         = alu_src1_sel_rs1 ? rs1_data:
                                   alu_src1_sel_pc  ? pc:
                                                      32'd0;

    wire        alu_src2_sel_rs2 = alu_src2_sel == 'd1;
    wire        alu_src2_sel_imm = alu_src2_sel == 'd2;
    wire [31:0] alu_src2         = alu_src2_sel_rs2 ? rs2_data:
                                   alu_src2_sel_imm ? imm:
                                                      32'd0;

    alu alu (
        alu_op,
        alu_src1,
        alu_src2,
        alu_rslt
    );

    wire        bru_cmp_src1_sel_rs1 = bru_cmp_src1_sel == 'd1;
    wire [31:0] bru_cmp_src1         = bru_cmp_src1_sel_rs1 ? rs1_data : 32'd0;

    wire        bru_cmp_src2_sel_rs2 = bru_cmp_src2_sel == 'd1;
    wire [31:0] bru_cmp_src2         = bru_cmp_src2_sel_rs2 ? rs2_data : 32'd0;

    wire        bru_br_base_sel_rs1 = bru_br_base_sel == 'd1;
    wire        bru_br_base_sel_pc  = bru_br_base_sel == 'd1;
    wire [31:0] bru_br_base         = bru_br_base_sel_rs1 ? rs1_data:
                                      bru_br_base_sel_pc  ? pc:
                                                            32'd0;

    wire        bru_br_offset_sel_imm = bru_br_offset_sel == 'd1;
    wire [31:0] bru_br_offset         = bru_br_offset_sel_imm ? imm : 32'd0;
                                     
    bru bru (
        bru_op,
        bru_cmp_src1,
        bru_cmp_src2,
        bru_br_taken,
        bru_br_base,
        bru_br_offset,
        bru_br_dest
    );

    wire        lsu_base_sel_rs1 = lsu_base_sel == 'd1;
    wire [31:0] lsu_base         = lsu_base_sel_rs1 ? rs1_data : 32'd0;

    wire        lsu_offset_sel_imm = lsu_offset_sel == 'd1;
    wire [31:0] lsu_offset         = lsu_offset_sel_imm ? imm : 32'd0;

    wire        lsu_sdata_sel_rs2 = lsu_sdata_sel == 'd1;
    wire [31:0] lsu_sdata         = lsu_sdata_sel_rs2 ? rs2_data : 32'd0;

    lsu lsu (
        clk,
        rst_n,
        en,
        lsu_op,
        lsu_base,
        lsu_offset,
        lsu_ldata,
        lsu_sdata,
        mem_req_valid,
        mem_req_ready,
        mem_req_addr,
        mem_req_write,
        mem_req_wdata,
        mem_req_wstrb,
        mem_rsp_valid,
        mem_rsp_ready,
        mem_rsp_rdata,
        mem_rsp_error
    );

endmodule
