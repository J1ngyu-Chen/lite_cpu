`include "../../define.vh"

module idu(
    input clk,
    input rst_n,
    input en,

    input [`IW-1:0] instr,

    output dec_lui,
    output dec_auipc,
    output dec_jal,
    output dec_jalr,
    output dec_beq,
    output dec_bne,
    output dec_blt,
    output dec_bge,
    output dec_bltu,
    output dec_bgeu,
    output dec_lb,
    output dec_lh,
    output dec_lw,
    output dec_lbu,
    output dec_lhu,
    output dec_sb,
    output dec_sh,
    output dec_sw,
    output dec_addi,
    output dec_slti,
    output dec_sltiu,
    output dec_xori,
    output dec_ori,
    output dec_andi,
    output dec_slli,
    output dec_srli,
    output dec_srai,
    output dec_add,
    output dec_sub,
    output dec_sll,
    output dec_slt,
    output dec_sltu,
    output dec_xor,
    output dec_srl,
    output dec_sra,
    output dec_or,
    output dec_and,
    output dec_fence,
    output dec_fence_tso,
    output dec_pause,
    output dec_ecall,
    output dec_ebreak
);
    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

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

    assign dec_lui    = rvop_lui;
    assign dec_auipc  = rvop_auipc;
    assign dec_jal    = rvop_jal;
    assign dec_jalr   = funct3_000 & rvop_jalr;
    assign dec_beq    = funct3_000 & rvop_branch;
    assign dec_bne    = funct3_001 & rvop_branch;
    assign dec_blt    = funct3_100 & rvop_branch;
    assign dec_bge    = funct3_101 & rvop_branch;
    assign dec_bltu   = funct3_110 & rvop_branch;
    assign dec_bgeu   = funct3_111 & rvop_branch;
    assign dec_lb     = funct3_000 & rvop_load;
    assign dec_lh     = funct3_001 & rvop_load;
    assign dec_lw     = funct3_010 & rvop_load;
    assign dec_lbu    = funct3_100 & rvop_load;
    assign dec_lhu    = funct3_101 & rvop_load;
    assign dec_sb     = funct3_000 & rvop_store;
    assign dec_sh     = funct3_001 & rvop_store;
    assign dec_sw     = funct3_010 & rvop_store;
    assign dec_addi   = funct3_000 & rvop_op_imm;
    assign dec_slti   = funct3_010 & rvop_op_imm;
    assign dec_sltiu  = funct3_011 & rvop_op_imm;
    assign dec_xori   = funct3_100 & rvop_op_imm;
    assign dec_ori    = funct3_110 & rvop_op_imm;
    assign dec_andi   = funct3_111 & rvop_op_imm;
    assign dec_slli   = funct7_0000000 & funct3_001 & rvop_op_imm;
    assign dec_srli   = funct7_0000000 & funct3_101 & rvop_op_imm;
    assign dec_srai   = funct7_0100000 & funct3_101 & rvop_op_imm;
    assign dec_add    = funct7_0000000 & funct3_000 & rvop_op;
    assign dec_sub    = funct7_0100000 & funct3_000 & rvop_op;
    assign dec_sll    = funct7_0000000 & funct3_001 & rvop_op;
    assign dec_slt    = funct7_0000000 & funct3_010 & rvop_op;
    assign dec_sltu   = funct7_0000000 & funct3_011 & rvop_op;
    assign dec_xor    = funct7_0000000 & funct3_100 & rvop_op;
    assign dec_srl    = funct7_0000000 & funct3_101 & rvop_op;
    assign dec_sra    = funct7_0100000 & funct3_101 & rvop_op;
    assign dec_or     = funct7_0000000 & funct3_110 & rvop_op;
    assign dec_and    = funct7_0000000 & funct3_111 & rvop_op;
    assign dec_fence  = funct3_000 & rvop_misc_mem;
    // assign dec_fence_tso  = funct3_000 & rvop_misc_mem;
    assign dec_pause  = (instr[31:15] == 17'b0000_0001_0000_00000) & funct3_000 & (instr[11:7] == 5'b00000) & rvop_misc_mem;
    assign dec_ecall  = (instr[31:15] == 17'b000000000000_00000)   & funct3_000 & (instr[11:7] == 5'b00000) & rvop_system;
    assign dec_ebreak = (instr[31:15] == 17'b000000000001_00000)   & funct3_000 & (instr[11:7] == 5'b00000) & rvop_system;

    wire [31:0] imm_i = {{21{instr[31]}}, instr[30:25], instr[24:21], instr[20]};
    wire [31:0] imm_s = {{21{instr[31]}}, instr[30:25], instr[11:8], instr[7]};
    wire [31:0] imm_b = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_u = {instr[31], instr[30:20], instr[19:12], 12'd0};
    wire [31:0] imm_j = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:25], instr[24:21], 1'b0};

    wire type_r = rvop_op;
    wire type_i = rvop_op_imm | rvop_jalr | rvop_load;
    wire type_s = rvop_store;
    wire type_b = rvop_branch;
    wire type_u = rvop_lui | rvop_auipc;
    wire type_j = rvop_jal;

    wire [31:0] imm = type_i ? imm_i:
                      type_s ? imm_s:
                      type_b ? imm_b:
                      type_u ? imm_u:
                      type_j ? imm_j:
                               32'd0;

    wire [4:0] rs1_addr, rs2_addr;


    
endmodule
