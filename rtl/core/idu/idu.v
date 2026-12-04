`include "../../define.vh"

module idu(
    input clk_i,
    input rst_ni,

    input stall_i,
    input flush_i,

    input  req_valid_i,
    output req_ready_o,

    input  rsp_ready_i,
    output rsp_valid_o,

    input [31:0] instr_i,
    input [31:0] pc_i,

    output [4:0]  rs1_addr_o, rs2_addr_o,
    output [31:0] imm_o, pc_o,

    output [1:0] fu_type_o,

    output [3:0] alu_op_o,
    output [1:0] alu_src1_sel_o,
    output [1:0] alu_src2_sel_o,

    output [2:0] bru_op_o,
    output       bru_src1_sel_o,
    output       bru_src2_sel_o,
    output [1:0] bru_base_sel_o,
    output       bru_offset_sel_o,

    output [3:0] lsu_op_o,
    output       lsu_base_sel_o,
    output       lsu_offset_sel_o,
    output       lsu_sdata_sel_o
);
    wire [6:0] opcode = instr_i[6:0];
    wire [2:0] funct3 = instr_i[14:12];
    wire [6:0] funct7 = instr_i[31:25];
    wire [4:0] rs1 = instr_i[19:15];
    wire [4:0] rs2 = instr_i[24:20];

    wire opcode_1_0_00 = opcode[1:0] == 2'b00;
    wire opcode_1_0_01 = opcode[1:0] == 2'b01;
    wire opcode_1_0_10 = opcode[1:0] == 2'b10;
    wire opcode_1_0_11 = opcode[1:0] == 2'b11;

    wire opcode_4_2_000 = opcode[4:2] == 3'b000;
    wire opcode_4_2_001 = opcode[4:2] == 3'b001;
    wire opcode_4_2_010 = opcode[4:2] == 3'b010;
    wire opcode_4_2_011 = opcode[4:2] == 3'b011;
    wire opcode_4_2_100 = opcode[4:2] == 3'b100;
    wire opcode_4_2_101 = opcode[4:2] == 3'b101;
    wire opcode_4_2_110 = opcode[4:2] == 3'b110;
    wire opcode_4_2_111 = opcode[4:2] == 3'b111;

    wire opcode_6_5_00 = opcode[6:5] == 2'b00;
    wire opcode_6_5_01 = opcode[6:5] == 2'b01;
    wire opcode_6_5_10 = opcode[6:5] == 2'b10;
    wire opcode_6_5_11 = opcode[6:5] == 2'b11;

    wire rvop_load      = opcode_6_5_00 & opcode_4_2_000 & opcode_1_0_11;
    wire rvop_store     = opcode_6_5_01 & opcode_4_2_000 & opcode_1_0_11;
    wire rvop_madd      = opcode_6_5_10 & opcode_4_2_000 & opcode_1_0_11;
    wire rvop_branch    = opcode_6_5_11 & opcode_4_2_000 & opcode_1_0_11;
    wire rvop_load_fp   = opcode_6_5_00 & opcode_4_2_001 & opcode_1_0_11;
    wire rvop_store_fp  = opcode_6_5_01 & opcode_4_2_001 & opcode_1_0_11;
    wire rvop_msub      = opcode_6_5_10 & opcode_4_2_001 & opcode_1_0_11;
    wire rvop_jalr      = opcode_6_5_11 & opcode_4_2_001 & opcode_1_0_11;
    // wire rvop_custom_0  = opcode_6_5_00 & opcode_4_2_010 & opcode_1_0_11;
    // wire rvop_custom_1  = opcode_6_5_01 & opcode_4_2_010 & opcode_1_0_11;
    wire rvop_nmsub     = opcode_6_5_10 & opcode_4_2_010 & opcode_1_0_11;
    // wire rvop_reserved  = opcode_6_5_11 & opcode_4_2_010 & opcode_1_0_11;
    wire rvop_misc_mem  = opcode_6_5_00 & opcode_4_2_011 & opcode_1_0_11;
    wire rvop_amo       = opcode_6_5_01 & opcode_4_2_011 & opcode_1_0_11;
    wire rvop_nmadd     = opcode_6_5_10 & opcode_4_2_011 & opcode_1_0_11;
    wire rvop_jal       = opcode_6_5_11 & opcode_4_2_011 & opcode_1_0_11;
    wire rvop_op_imm    = opcode_6_5_00 & opcode_4_2_100 & opcode_1_0_11;
    wire rvop_op        = opcode_6_5_01 & opcode_4_2_100 & opcode_1_0_11;
    wire rvop_op_fp     = opcode_6_5_10 & opcode_4_2_100 & opcode_1_0_11;
    wire rvop_system    = opcode_6_5_11 & opcode_4_2_100 & opcode_1_0_11;
    wire rvop_auipc     = opcode_6_5_00 & opcode_4_2_101 & opcode_1_0_11;
    wire rvop_lui       = opcode_6_5_01 & opcode_4_2_101 & opcode_1_0_11;
    wire rvop_op_v      = opcode_6_5_10 & opcode_4_2_101 & opcode_1_0_11;
    wire rvop_op_ve     = opcode_6_5_11 & opcode_4_2_101 & opcode_1_0_11;
    wire rvop_op_imm_32 = opcode_6_5_00 & opcode_4_2_110 & opcode_1_0_11;
    wire rvop_op_32     = opcode_6_5_01 & opcode_4_2_110 & opcode_1_0_11;
    // wire rvop_custom_2  = opcode_6_5_10 & opcode_4_2_110 & opcode_1_0_11;
    // wire rvop_custom_3  = opcode_6_5_11 & opcode_4_2_110 & opcode_1_0_11;

    wire funct3_000 = funct3 == 3'b000;
    wire funct3_001 = funct3 == 3'b001;
    wire funct3_010 = funct3 == 3'b010;
    wire funct3_011 = funct3 == 3'b011;
    wire funct3_100 = funct3 == 3'b100;
    wire funct3_101 = funct3 == 3'b101;
    wire funct3_110 = funct3 == 3'b110;
    wire funct3_111 = funct3 == 3'b111;

    wire funct7_0000000 = funct7 == 7'b0000000;
    wire funct7_0100000 = funct7 == 7'b0100000;

    wire dec_lui    = rvop_lui;
    wire dec_auipc  = rvop_auipc;
    wire dec_jal    = rvop_jal;
    wire dec_jalr   = funct3_000 & rvop_jalr;
    wire dec_beq    = funct3_000 & rvop_branch;
    wire dec_bne    = funct3_001 & rvop_branch;
    wire dec_blt    = funct3_100 & rvop_branch;
    wire dec_bge    = funct3_101 & rvop_branch;
    wire dec_bltu   = funct3_110 & rvop_branch;
    wire dec_bgeu   = funct3_111 & rvop_branch;
    wire dec_lb     = funct3_000 & rvop_load;
    wire dec_lh     = funct3_001 & rvop_load;
    wire dec_lw     = funct3_010 & rvop_load;
    wire dec_lbu    = funct3_100 & rvop_load;
    wire dec_lhu    = funct3_101 & rvop_load;
    wire dec_sb     = funct3_000 & rvop_store;
    wire dec_sh     = funct3_001 & rvop_store;
    wire dec_sw     = funct3_010 & rvop_store;
    wire dec_addi   = funct3_000 & rvop_op_imm;
    wire dec_slti   = funct3_010 & rvop_op_imm;
    wire dec_sltiu  = funct3_011 & rvop_op_imm;
    wire dec_xori   = funct3_100 & rvop_op_imm;
    wire dec_ori    = funct3_110 & rvop_op_imm;
    wire dec_andi   = funct3_111 & rvop_op_imm;
    wire dec_slli   = funct7_0000000 & funct3_001 & rvop_op_imm;
    wire dec_srli   = funct7_0000000 & funct3_101 & rvop_op_imm;
    wire dec_srai   = funct7_0100000 & funct3_101 & rvop_op_imm;
    wire dec_add    = funct7_0000000 & funct3_000 & rvop_op;
    wire dec_sub    = funct7_0100000 & funct3_000 & rvop_op;
    wire dec_sll    = funct7_0000000 & funct3_001 & rvop_op;
    wire dec_slt    = funct7_0000000 & funct3_010 & rvop_op;
    wire dec_sltu   = funct7_0000000 & funct3_011 & rvop_op;
    wire dec_xor    = funct7_0000000 & funct3_100 & rvop_op;
    wire dec_srl    = funct7_0000000 & funct3_101 & rvop_op;
    wire dec_sra    = funct7_0100000 & funct3_101 & rvop_op;
    wire dec_or     = funct7_0000000 & funct3_110 & rvop_op;
    wire dec_and    = funct7_0000000 & funct3_111 & rvop_op;
    wire dec_fence  = funct3_000 & rvop_misc_mem;
    // wire dec_fence_tso  = funct3_000 & rvop_misc_mem;
    wire dec_pause  = (instr_i[31:15] == 17'b0000_0001_0000_00000) & funct3_000 & (instr_i[11:7] == 5'b00000) & rvop_misc_mem;
    wire dec_ecall  = (instr_i[31:15] == 17'b000000000000_00000)   & funct3_000 & (instr_i[11:7] == 5'b00000) & rvop_system;
    wire dec_ebreak = (instr_i[31:15] == 17'b000000000001_00000)   & funct3_000 & (instr_i[11:7] == 5'b00000) & rvop_system;

    wire instr_type_r = rvop_op;
    wire instr_type_i = rvop_op_imm | rvop_jalr | rvop_load;
    wire instr_type_s = rvop_store;
    wire instr_type_b = rvop_branch;
    wire instr_type_u = rvop_lui | rvop_auipc;
    wire instr_type_j = rvop_jal;

    wire [31:0] imm_i = {{21{instr_i[31]}}, instr_i[30:25], instr_i[24:21], instr_i[20]};
    wire [31:0] imm_s = {{21{instr_i[31]}}, instr_i[30:25], instr_i[11:8], instr_i[7]};
    wire [31:0] imm_b = {{20{instr_i[31]}}, instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
    wire [31:0] imm_u = {instr_i[31], instr_i[30:20], instr_i[19:12], 12'd0};
    wire [31:0] imm_j = {{12{instr_i[31]}}, instr_i[19:12], instr_i[20], instr_i[30:25], instr_i[24:21], 1'b0};

    wire [31:0] imm_d = instr_type_i ? imm_i:
                        instr_type_s ? imm_s:
                        instr_type_b ? imm_b:
                        instr_type_u ? imm_u:
                        instr_type_j ? imm_j:
                                       32'd0;

    wire [4:0] rs1_addr_d = rs1; 
    wire [4:0] rs2_addr_d = rs2;


    wire fu_type_alu = alu_op_o != 4'b0000;
    wire fu_type_bru = bru_op_o != 3'b000;
    wire fu_type_lsu = lsu_op_o != 4'b0000;

    assign fu_type_o = fu_type_alu ? 'd1:
                       fu_type_bru ? 'd2:
                       fu_type_lsu ? 'd3:
                                     'd0;

    wire alu_op_add  = dec_add  | dec_addi | dec_auipc;
    wire alu_op_sub  = dec_sub;
    wire alu_op_slt  = dec_slt  | dec_slti;
    wire alu_op_sltu = dec_sltu | dec_sltiu;
    wire alu_op_xor  = dec_xor  | dec_xori;
    wire alu_op_or   = dec_or   | dec_ori;
    wire alu_op_and  = dec_and  | dec_andi;
    wire alu_op_sll  = dec_sll  | dec_slli;
    wire alu_op_srl  = dec_srl  | dec_srli;
    wire alu_op_sra  = dec_sra  | dec_srai;

    wire [3:0] alu_op_d = alu_op_add  ? 4'b0001:
                          alu_op_sub  ? 4'b0010:
                          alu_op_slt  ? 4'b0011:
                          alu_op_sltu ? 4'b0100:
                          alu_op_xor  ? 4'b0101:
                          alu_op_or   ? 4'b0110:
                          alu_op_and  ? 4'b0111:
                          alu_op_sll  ? 4'b1000:
                          alu_op_srl  ? 4'b1001:
                          alu_op_sra  ? 4'b1010:
                                        4'b0000;

    wire       alu_src1_sel_rs1 = fu_type_alu & ~dec_auipc;
    wire       alu_src1_sel_pc  = fu_type_alu &  dec_auipc;
    wire [1:0] alu_src1_sel_d   = alu_src1_sel_rs1 ? 'd1:
                                  alu_src1_sel_pc  ? 'd2:
                                                     'd0;
    wire       alu_src2_sel_rs2 = fu_type_alu &  instr_type_r;
    wire       alu_src2_sel_imm = fu_type_alu & ~instr_type_r;
    wire [1:0] alu_src2_sel_d   = alu_src2_sel_rs2 ? 'd1:
                                  alu_src2_sel_imm ? 'd2:
                                                     'd0;

    wire bru_op_ncond = dec_jalr;
    wire bru_op_beq   = dec_beq;
    wire bru_op_bne   = dec_bne;
    wire bru_op_blt   = dec_blt;
    wire bru_op_bge   = dec_bge;
    wire bru_op_bltu  = dec_bltu;
    wire bru_op_bgeu  = dec_bgeu;

    wire [2:0] bru_op_d = bru_op_ncond ? 3'b001:
                          bru_op_beq   ? 3'b010:
                          bru_op_bne   ? 3'b011:
                          bru_op_blt   ? 3'b100:
                          bru_op_bge   ? 3'b101:
                          bru_op_bltu  ? 3'b110:
                          bru_op_bgeu  ? 3'b111:
                                         3'b000;

    wire bru_src1_sel_rs1 = fu_type_bru & ~bru_op_ncond;
    wire bru_src1_sel_d   = bru_src1_sel_rs1 ? 'd1 : 'd0;
    wire bru_src2_sel_rs2 = fu_type_bru & ~bru_op_ncond;
    wire bru_src2_sel_d   = bru_src2_sel_rs2 ? 'd1 : 'd0;
    wire       bru_base_sel_rs1 = fu_type_bru &  bru_op_ncond;
    wire       bru_base_sel_pc  = fu_type_bru & ~bru_op_ncond;
    wire [1:0] bru_base_sel_d   = bru_base_sel_rs1 ? 'd1:
                                  bru_base_sel_pc  ? 'd2:
                                                     'd0;
    wire bru_offset_sel_o_imm = fu_type_bru;
    wire bru_offset_sel_o_d   = bru_offset_sel_o_imm ? 'd1 : 'd0;


    wire lsu_op_lb  = dec_lb;
    wire lsu_op_lh  = dec_lh;
    wire lsu_op_lw  = dec_lw;
    wire lsu_op_lbu = dec_lbu;
    wire lsu_op_lhu = dec_lhu;
    wire lsu_op_sb  = dec_sb;
    wire lsu_op_sh  = dec_sh;
    wire lsu_op_sw  = dec_sw;

    wire [3:0] lsu_op_d = lsu_op_lb  ? 4'b0001:
                          lsu_op_lh  ? 4'b0010:
                          lsu_op_lw  ? 4'b0011:
                          lsu_op_lbu ? 4'b0011:
                          lsu_op_lhu ? 4'b0100:
                          lsu_op_sb  ? 4'b1000:
                          lsu_op_sh  ? 4'b1001:
                          lsu_op_sw  ? 4'b1010:
                                       4'b0000;

    wire lsu_base_sel_rs1 = fu_type_lsu;
    wire lsu_base_sel_d   = lsu_base_sel_rs1 ? 'd1:
                                               'd0;

    wire lsu_offset_sel_imm = fu_type_lsu;
    wire lsu_offset_sel_d   = lsu_offset_sel_imm ? 'd1:
                                                   'd0;

    wire lsu_sdata_sel_rs2 = fu_type_lsu & instr_type_s;
    wire lsu_sdata_sel_d   = lsu_sdata_sel_rs2 ? 'd1:
                                                 'd0;



    assign req_ready_o = (!rsp_valid_o || rsp_ready_i) && ~stall_i;
    wire ppl_lden = req_valid_i && req_ready_o;

    wire valid_d = req_valid_i && !flush_i;

    dfflr #(1) valid_r(
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (valid_d),
        .q_o   (rsp_valid_o)
    );

    dfflr #(5) rs1_addr_r(
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (rs1_addr_d),
        .q_o   (rs1_addr_o)
    );

    dfflr #(5) rs2_addr_r(
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (rs2_addr_d),
        .q_o   (rs2_addr_o)
    );

    dfflr #(32) imm_r(
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (imm_d),
        .q_o   (imm_o)
    );

    dfflr #(32) pc_r(
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (pc_i),
        .q_o   (pc_o)
    );

    dfflr #(4) alu_op_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (alu_op_d),
        .q_o   (alu_op_o)
    );

    dfflr #(2) alu_src1_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (alu_src1_sel_d),
        .q_o   (alu_src1_sel_o)
    );

    dfflr #(2) alu_src2_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (alu_src2_sel_d),
        .q_o   (alu_src2_sel_o)
    );

    dfflr #(3) bru_op_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (bru_op_d),
        .q_o   (bru_op_o)
    );

    dfflr #(1) bru_src1_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (bru_src1_sel_d),
        .q_o   (bru_src1_sel_o)
    );

    dfflr #(1) bru_src2_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (bru_src2_sel_d),
        .q_o   (bru_src2_sel_o)
    );

    dfflr #(2) bru_base_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (bru_base_sel_d),
        .q_o   (bru_base_sel_o)
    );

    dfflr #(1) bru_offset_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (bru_offset_sel_o_d),
        .q_o   (bru_offset_sel_o)
    );

    dfflr #(4) lsu_op_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (lsu_op_d),
        .q_o   (lsu_op_o)
    );

    dfflr #(1) lsu_base_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (lsu_base_sel_d),
        .q_o   (lsu_base_sel_o)
    );

    dfflr #(1) lsu_offset_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (lsu_offset_sel_d),
        .q_o   (lsu_offset_sel_o)
    );

    dfflr #(1) lsu_sdata_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(ppl_lden),
        .d_i   (lsu_sdata_sel_d),
        .q_o   (lsu_sdata_sel_o)
    );

endmodule
