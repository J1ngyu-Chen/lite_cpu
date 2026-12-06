`include "../../define.vh"

module ifdec(
    input [31:0] instr_i,

    output dec_rvop_jal_o,
    output dec_rvop_jalr_o,
    output dec_rvop_branch_o,
    output [4:0]  rs1_addr_o,
    output [31:0] imm_o
);
    wire [6:0] opcode = instr_i[6:0];
    wire [2:0] funct3 = instr_i[14:12];
    wire [6:0] funct7 = instr_i[31:25];
    wire [4:0] rs1    = instr_i[19:15];
    wire [4:0] rs2    = instr_i[24:20];
    wire [4:0] rd     = instr_i[11:7];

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

    wire instr_type_r = rvop_op;
    wire instr_type_i = rvop_op_imm | rvop_jalr | rvop_load;
    wire instr_type_s = rvop_store;
    wire instr_type_b = rvop_branch;
    wire instr_type_u = rvop_lui | rvop_auipc;
    wire instr_type_j = rvop_jal;

    assign rs1_addr_o = rs1; 

    wire [31:0] imm_i = {{21{instr_i[31]}}, instr_i[30:25], instr_i[24:21], instr_i[20]};
    wire [31:0] imm_s = {{21{instr_i[31]}}, instr_i[30:25], instr_i[11:8], instr_i[7]};
    wire [31:0] imm_b = {{20{instr_i[31]}}, instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
    wire [31:0] imm_u = {instr_i[31], instr_i[30:20], instr_i[19:12], 12'd0};
    wire [31:0] imm_j = {{12{instr_i[31]}}, instr_i[19:12], instr_i[20], instr_i[30:25], instr_i[24:21], 1'b0};

    assign imm_o = instr_type_i ? imm_i:
                   instr_type_s ? imm_s:
                   instr_type_b ? imm_b:
                   instr_type_u ? imm_u:
                   instr_type_j ? imm_j:
                                  'd0;
    
endmodule
