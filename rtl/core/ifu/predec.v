`include "../../define.vh"

module predec(
    input [`IW-1:0] instr,

    output dec_op_jal,
    output dec_op_jalr,
    output dec_op_branch,
    output [`DW-1:0] offset
);
    wire [6:0] opcode = instr[6:0];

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

    

endmodule
