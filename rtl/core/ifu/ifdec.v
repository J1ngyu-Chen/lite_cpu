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

    wire instr_type_r = rvop_op;
    wire instr_type_i = rvop_op_imm || rvop_jalr || rvop_load;
    wire instr_type_s = rvop_store;
    wire instr_type_b = rvop_branch;
    wire instr_type_u = rvop_lui || rvop_auipc;
    wire instr_type_j = rvop_jal;

    wire [31:0] imm_i = {{21{instr_i[31]}}, instr_i[30:25], instr_i[24:21], instr_i[20]};
    wire [31:0] imm_s = {{21{instr_i[31]}}, instr_i[30:25], instr_i[11:8], instr_i[7]};
    wire [31:0] imm_b = {{20{instr_i[31]}}, instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
    wire [31:0] imm_u = {instr_i[31], instr_i[30:20], instr_i[19:12], 12'd0};
    wire [31:0] imm_j = {{12{instr_i[31]}}, instr_i[19:12], instr_i[20], instr_i[30:25], instr_i[24:21], 1'b0};

    assign dec_rvop_jal_o    = rvop_jal;
    assign dec_rvop_jalr_o   = rvop_jalr;
    assign dec_rvop_branch_o = rvop_branch;

    assign rs1_addr_o = rs1; 

    assign imm_o = instr_type_i ? imm_i:
                   instr_type_s ? imm_s:
                   instr_type_b ? imm_b:
                   instr_type_u ? imm_u : imm_j;
    
endmodule
