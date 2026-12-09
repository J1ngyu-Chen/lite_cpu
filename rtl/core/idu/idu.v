`include "../../define.vh"

module idu(
    input clk_i,
    input rst_ni,

    // Pipeline control
    input stall_i,
    input flush_i,

    // Pipeline input
    output        in_ready_o,
    input         in_valid_i,
    input  [31:0] instr_i,
    input  [31:0] pc_i,
    input         pred_taken_i,
    input  [31:0] pred_target_i,

    // Pipeline output
    input         out_ready_i,
    output        out_valid_o,
    output [31:0] pc_o,
    output        pred_taken_o,
    output [31:0] pred_target_o,
    output [31:0] imm_o,
    output [4:0]  rs1_addr_o, 
    output [4:0]  rs2_addr_o,
    output        rd_wen_o,
    output [4:0]  rd_addr_o,
    output [1:0]  fu_type_o,
    output [3:0]  alu_op_o,
    output        alu_src1_sel_o,
    output        alu_src2_sel_o,
    output [2:0]  bru_op_o,
    output        bru_base_sel_o,
    output [3:0]  lsu_op_o
);

    ///////////////////////
    // Instruction Field //
    ///////////////////////
    wire [6:0] opcode = instr_i[6:0];
    wire [2:0] funct3 = instr_i[14:12];
    wire [6:0] funct7 = instr_i[31:25];
    wire [4:0] rs1    = instr_i[19:15];
    wire [4:0] rs2    = instr_i[24:20];
    wire [4:0] rd     = instr_i[11:7];

    //////////////////////////////////////
    // Intermediate Decoding of Opcodes //
    //////////////////////////////////////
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

    //////////////////////////////////
    // Decoding of RISC-V Operation //
    //////////////////////////////////
    wire rvop_load      = opcode_6_5_00 && opcode_4_2_000 && opcode_1_0_11;
    wire rvop_store     = opcode_6_5_01 && opcode_4_2_000 && opcode_1_0_11;
    wire rvop_madd      = opcode_6_5_10 && opcode_4_2_000 && opcode_1_0_11;
    wire rvop_branch    = opcode_6_5_11 && opcode_4_2_000 && opcode_1_0_11;
    wire rvop_load_fp   = opcode_6_5_00 && opcode_4_2_001 && opcode_1_0_11;
    wire rvop_store_fp  = opcode_6_5_01 && opcode_4_2_001 && opcode_1_0_11;
    wire rvop_msub      = opcode_6_5_10 && opcode_4_2_001 && opcode_1_0_11;
    wire rvop_jalr      = opcode_6_5_11 && opcode_4_2_001 && opcode_1_0_11;
    // wire rvop_custom_0  = opcode_6_5_00 && opcode_4_2_010 && opcode_1_0_11;
    // wire rvop_custom_1  = opcode_6_5_01 && opcode_4_2_010 && opcode_1_0_11;
    wire rvop_nmsub     = opcode_6_5_10 && opcode_4_2_010 && opcode_1_0_11;
    // wire rvop_reserved  = opcode_6_5_11 && opcode_4_2_010 && opcode_1_0_11;
    wire rvop_misc_mem  = opcode_6_5_00 && opcode_4_2_011 && opcode_1_0_11;
    wire rvop_amo       = opcode_6_5_01 && opcode_4_2_011 && opcode_1_0_11;
    wire rvop_nmadd     = opcode_6_5_10 && opcode_4_2_011 && opcode_1_0_11;
    wire rvop_jal       = opcode_6_5_11 && opcode_4_2_011 && opcode_1_0_11;
    wire rvop_op_imm    = opcode_6_5_00 && opcode_4_2_100 && opcode_1_0_11;
    wire rvop_op        = opcode_6_5_01 && opcode_4_2_100 && opcode_1_0_11;
    wire rvop_op_fp     = opcode_6_5_10 && opcode_4_2_100 && opcode_1_0_11;
    wire rvop_system    = opcode_6_5_11 && opcode_4_2_100 && opcode_1_0_11;
    wire rvop_auipc     = opcode_6_5_00 && opcode_4_2_101 && opcode_1_0_11;
    wire rvop_lui       = opcode_6_5_01 && opcode_4_2_101 && opcode_1_0_11;
    wire rvop_op_v      = opcode_6_5_10 && opcode_4_2_101 && opcode_1_0_11;
    wire rvop_op_ve     = opcode_6_5_11 && opcode_4_2_101 && opcode_1_0_11;
    wire rvop_op_imm_32 = opcode_6_5_00 && opcode_4_2_110 && opcode_1_0_11;
    wire rvop_op_32     = opcode_6_5_01 && opcode_4_2_110 && opcode_1_0_11;
    // wire rvop_custom_2  = opcode_6_5_10 && opcode_4_2_110 && opcode_1_0_11;
    // wire rvop_custom_3  = opcode_6_5_11 && opcode_4_2_110 & opcode_1_0_11;

    /////////////////////////////////////
    // Intermediate Decoding of Funct3 //
    /////////////////////////////////////
    wire funct3_000 = funct3 == 3'b000;
    wire funct3_001 = funct3 == 3'b001;
    wire funct3_010 = funct3 == 3'b010;
    wire funct3_011 = funct3 == 3'b011;
    wire funct3_100 = funct3 == 3'b100;
    wire funct3_101 = funct3 == 3'b101;
    wire funct3_110 = funct3 == 3'b110;
    wire funct3_111 = funct3 == 3'b111;

    /////////////////////////////////////
    // Intermediate Decoding of Funct7 //
    /////////////////////////////////////
    wire funct7_0000000 = funct7 == 7'b0000000;
    wire funct7_0100000 = funct7 == 7'b0100000;

    //////////////////////////////
    // Decoding of Instructions //
    //////////////////////////////
    wire instr_lui    = rvop_lui;
    wire instr_auipc  = rvop_auipc;
    wire instr_jal    = rvop_jal;
    wire instr_jalr   = funct3_000 && rvop_jalr;
    wire instr_beq    = funct3_000 && rvop_branch;
    wire instr_bne    = funct3_001 && rvop_branch;
    wire instr_blt    = funct3_100 && rvop_branch;
    wire instr_bge    = funct3_101 && rvop_branch;
    wire instr_bltu   = funct3_110 && rvop_branch;
    wire instr_bgeu   = funct3_111 && rvop_branch;
    wire instr_lb     = funct3_000 && rvop_load;
    wire instr_lh     = funct3_001 && rvop_load;
    wire instr_lw     = funct3_010 && rvop_load;
    wire instr_lbu    = funct3_100 && rvop_load;
    wire instr_lhu    = funct3_101 && rvop_load;
    wire instr_sb     = funct3_000 && rvop_store;
    wire instr_sh     = funct3_001 && rvop_store;
    wire instr_sw     = funct3_010 && rvop_store;
    wire instr_addi   = funct3_000 && rvop_op_imm;
    wire instr_slti   = funct3_010 && rvop_op_imm;
    wire instr_sltiu  = funct3_011 && rvop_op_imm;
    wire instr_xori   = funct3_100 && rvop_op_imm;
    wire instr_ori    = funct3_110 && rvop_op_imm;
    wire instr_andi   = funct3_111 && rvop_op_imm;
    wire instr_slli   = funct7_0000000 && funct3_001 && rvop_op_imm;
    wire instr_srli   = funct7_0000000 && funct3_101 && rvop_op_imm;
    wire instr_srai   = funct7_0100000 && funct3_101 && rvop_op_imm;
    wire instr_add    = funct7_0000000 && funct3_000 && rvop_op;
    wire instr_sub    = funct7_0100000 && funct3_000 && rvop_op;
    wire instr_sll    = funct7_0000000 && funct3_001 && rvop_op;
    wire instr_slt    = funct7_0000000 && funct3_010 && rvop_op;
    wire instr_sltu   = funct7_0000000 && funct3_011 && rvop_op;
    wire instr_xor    = funct7_0000000 && funct3_100 && rvop_op;
    wire instr_srl    = funct7_0000000 && funct3_101 && rvop_op;
    wire instr_sra    = funct7_0100000 && funct3_101 && rvop_op;
    wire instr_or     = funct7_0000000 && funct3_110 && rvop_op;
    wire instr_and    = funct7_0000000 && funct3_111 && rvop_op;
    wire instr_fence  = funct3_000 && rvop_misc_mem;
    // wire instr_fence_tso  = funct3_000 && rvop_misc_mem;
    wire instr_pause  = (instr_i[31:15] == 17'b0000_0001_0000_00000) && funct3_000 && (instr_i[11:7] == 5'b00000) && rvop_misc_mem;
    wire instr_ecall  = (instr_i[31:15] == 17'b000000000000_00000)   && funct3_000 && (instr_i[11:7] == 5'b00000) && rvop_system;
    wire instr_ebreak = (instr_i[31:15] == 17'b000000000001_00000)   && funct3_000 && (instr_i[11:7] == 5'b00000) && rvop_system;

    ///////////////////////////////////
    // Decoding of Instruction Types //
    ///////////////////////////////////
    wire instr_type_r = rvop_op;
    wire instr_type_i = rvop_op_imm || rvop_jalr || rvop_load;
    wire instr_type_s = rvop_store;
    wire instr_type_b = rvop_branch;
    wire instr_type_u = rvop_lui || rvop_auipc;
    wire instr_type_j = rvop_jal;

    ///////////////////////////
    // Decoding of Immediate //
    ///////////////////////////
    wire [31:0] imm_i = {{21{instr_i[31]}}, instr_i[30:25], instr_i[24:21], instr_i[20]};
    wire [31:0] imm_s = {{21{instr_i[31]}}, instr_i[30:25], instr_i[11:8], instr_i[7]};
    wire [31:0] imm_b = {{20{instr_i[31]}}, instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
    wire [31:0] imm_u = {instr_i[31], instr_i[30:20], instr_i[19:12], 12'd0};
    wire [31:0] imm_j = {{12{instr_i[31]}}, instr_i[19:12], instr_i[20], instr_i[30:25], instr_i[24:21], 1'b0};

    wire [31:0] imm_d = instr_type_i ? imm_i:
                        instr_type_s ? imm_s:
                        instr_type_b ? imm_b:
                        instr_type_u ? imm_u: imm_j;
    //////////////////////////////////////
    // Decoding of Register File Access //
    //////////////////////////////////////
    wire [4:0] rs1_addr_d = rs1; 
    wire [4:0] rs2_addr_d = rs2;

    wire       rd_wen_d = instr_type_r || instr_type_i || instr_type_u || instr_type_j;
    wire [4:0] rd_addr_d = rd;

    ///////////////////////
    // Choice of FU Type //
    ///////////////////////
    wire       fu_type_alu = rvop_op & rvop_auipc;
    wire       fu_type_bru = rvop_jal && rvop_jalr && rvop_branch;
    wire       fu_type_lsu = rvop_load && rvop_store;
    wire [1:0] fu_type_d = fu_type_alu ? 'd0 :
                           fu_type_bru ? 'd1 :
                           fu_type_lsu ? 'd2 : 'd3;

    ///////////////////////////////////////////
    // Determination of ALU Datapath Control //
    ///////////////////////////////////////////
    wire alu_op_add  = instr_add  || instr_addi || instr_auipc;
    wire alu_op_sub  = instr_sub;
    wire alu_op_slt  = instr_slt  || instr_slti;
    wire alu_op_sltu = instr_sltu || instr_sltiu;
    wire alu_op_xor  = instr_xor  || instr_xori;
    wire alu_op_or   = instr_or   || instr_ori;
    wire alu_op_and  = instr_and  || instr_andi;
    wire alu_op_sll  = instr_sll  || instr_slli;
    wire alu_op_srl  = instr_srl  || instr_srli;
    wire alu_op_sra  = instr_sra  || instr_srai;

    wire [3:0] alu_op_d = alu_op_add  ? 'd0:
                          alu_op_sub  ? 'd1:
                          alu_op_slt  ? 'd2:
                          alu_op_sltu ? 'd3:
                          alu_op_xor  ? 'd4:
                          alu_op_or   ? 'd5:
                          alu_op_and  ? 'd6:
                          alu_op_sll  ? 'd7:
                          alu_op_srl  ? 'd8: 'd9; // Default: alu_op_sra

    wire alu_src1_sel_pc  = instr_auipc;
    wire alu_src1_sel_d   = alu_src1_sel_pc ? 'd1: 'd0;

    wire alu_src2_sel_imm = ~instr_type_r;
    wire alu_src2_sel_d   = alu_src2_sel_imm ? 'd1: 'd0;

    ///////////////////////////////////////////
    // Determination of BRU Datapath Control //
    ///////////////////////////////////////////
    wire bru_op_ncond = instr_jal && instr_jalr;
    wire bru_op_beq   = instr_beq;
    wire bru_op_bne   = instr_bne;
    wire bru_op_blt   = instr_blt;
    wire bru_op_bge   = instr_bge;
    wire bru_op_bltu  = instr_bltu;
    wire bru_op_bgeu  = instr_bgeu;

    wire [2:0] bru_op_d = bru_op_ncond ? 'd0:
                          bru_op_beq   ? 'd1:
                          bru_op_bne   ? 'd2:
                          bru_op_blt   ? 'd3:
                          bru_op_bge   ? 'd4:
                          bru_op_bltu  ? 'd5: 'd6; // Default: bru_op_bgeu

    wire bru_base_sel_pc  = !rvop_jalr;
    wire bru_base_sel_d   = bru_base_sel_pc ? 'd1: 'd0;

    ///////////////////////////////////////////
    // Determination of LSU Datapath Control //
    ///////////////////////////////////////////
    wire lsu_op_lb  = instr_lb;
    wire lsu_op_lh  = instr_lh;
    wire lsu_op_lw  = instr_lw;
    wire lsu_op_lbu = instr_lbu;
    wire lsu_op_lhu = instr_lhu;
    wire lsu_op_sb  = instr_sb;
    wire lsu_op_sh  = instr_sh;
    wire lsu_op_sw  = instr_sw;

    wire [3:0] lsu_op_d = lsu_op_lb  ? 4'b0001:
                          lsu_op_lh  ? 4'b0010:
                          lsu_op_lw  ? 4'b0011:
                          lsu_op_lbu ? 4'b0011:
                          lsu_op_lhu ? 4'b0100:
                          lsu_op_sb  ? 4'b1000:
                          lsu_op_sh  ? 4'b1001:
                          lsu_op_sw  ? 4'b1010:
                                       4'b0000;

    //////////////
    // Pipeline //
    //////////////
    assign in_ready_o = (!out_valid_o || out_ready_i) && ~stall_i;
    wire pipe_lden = in_valid_i && in_ready_o;

    wire valid_d = in_valid_i && !flush_i;

    dfflr #(1) valid_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (valid_d),
        .q_o   (out_valid_o)
    ); 

    dfflr #(32) pc_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (pc_i),
        .q_o   (pc_o)
    );

    dfflr #(
        .Width(1)
    ) pred_taken_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (pred_taken_i),
        .q_o   (pred_taken_o)
    );

    dfflr #(
        .Width(32)
    ) pred_target_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (pred_target_i),
        .q_o   (pred_target_o)
    );

    dfflr #(32) imm_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (imm_d),
        .q_o   (imm_o)
    );

    dfflr #(5) rs1_addr_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (rs1_addr_d),
        .q_o   (rs1_addr_o)
    );

    dfflr #(5) rs2_addr_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (rs2_addr_d),
        .q_o   (rs2_addr_o)
    );

    dfflr #(1) rd_wen_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (rd_wen_d),
        .q_o   (rd_wen_o)
    );

    dfflr #(5) rd_addr_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (rd_addr_d),
        .q_o   (rd_addr_o)
    );

    dfflr #(2) fu_type_r(
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (fu_type_d),
        .q_o   (fu_type_o)
    );

    dfflr #(4) alu_op_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (alu_op_d),
        .q_o   (alu_op_o)
    );

    dfflr #(1) alu_src1_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (alu_src1_sel_d),
        .q_o   (alu_src1_sel_o)
    );

    dfflr #(1) alu_src2_sel_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (alu_src2_sel_d),
        .q_o   (alu_src2_sel_o)
    );

    dfflr #(3) bru_op_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (bru_op_d),
        .q_o   (bru_op_o)
    );

    dfflr #(1) bru_base_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (bru_base_sel_d),
        .q_o   (bru_base_sel_o)
    );

    dfflr #(4) lsu_op_r (
        .clk_i,
        .rst_ni,
        .lden_i(pipe_lden),
        .d_i   (lsu_op_d),
        .q_o   (lsu_op_o)
    );

endmodule
