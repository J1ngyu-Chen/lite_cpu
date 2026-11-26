`include "../../define.vh"

module dispatch (
    input clk,
    input rst_n,

    input dec_lui,
    input dec_auipc,
    input dec_jal,
    input dec_jalr,
    input dec_beq,
    input dec_bne,
    input dec_blt,
    input dec_bge,
    input dec_bltu,
    input dec_bgeu,
    input dec_lb,
    input dec_lh,
    input dec_lw,
    input dec_lbu,
    input dec_lhu,
    input dec_sb,
    input dec_sh,
    input dec_sw,
    input dec_addi,
    input dec_slti,
    input dec_sltiu,
    input dec_xori,
    input dec_ori,
    input dec_andi,
    input dec_slli,
    input dec_srli,
    input dec_srai,
    input dec_add,
    input dec_sub,
    input dec_sll,
    input dec_slt,
    input dec_sltu,
    input dec_xor,
    input dec_srl,
    input dec_sra,
    input dec_or,
    input dec_and,
    input dec_fence,
    input dec_fence_tso,
    input dec_pause,
    input dec_ecall,
    input dec_ebreak,

    output [1:0] fu_type,
    output [3:0] alu_op,
    output [1:0] alu_src1_sel,
    output [1:0] alu_src2_sel,

    output [2:0] bru_op,
    output       bru_cmp_src1_sel,
    output       bru_cmp_src2_sel,
    output       bru_br_base_sel,
    output       bru_br_offset_sel,
);
/*  
    0000 add  
    0001 sub
    0010 slt
    0011 sltu
    0100 xor
    0101 or
    0110 and
    0111 sll
    1000 srl
    1001 sra
    else nop
 */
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

    assign alu_op = alu_op_add  ? 4'b0001:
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

    wire alu_src1_sel_rs1 = ~(&alu_op) & ~dec_auipc;
    wire alu_src1_sel_pc  = dec_auipc;
    assign alu_src1_sel = alu_src1_sel_rs1 ? 'd1:
                          alu_src1_sel_pc  ? 'd2:
                                             'd0;

    wire alu_src2_sel_rs2 = ~(&alu_op) & type_r;
    wire alu_src2_sel_imm = ~(&alu_op) & ~type_r;
    assign alu_src2_sel = alu_src2_sel_rs2 ? 'd1:
                          alu_src2_sel_imm ? 'd2:
                                             'd0;

    assign bru_op = dec_jalr ? 3'b001:
                    dec_beq  ? 3'b010:
                    dec_bne  ? 3'b011:
                    dec_blt  ? 3'b100:
                    dec_bge  ? 3'b101:
                    dec_bltu ? 3'b110:
                    dec_bgeu ? 3'b111:
                               3'b000;

endmodule
