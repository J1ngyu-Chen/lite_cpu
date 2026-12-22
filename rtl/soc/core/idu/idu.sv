module idu
  import config_pkg::*;
(
    input logic clk,
    input logic rst_n,

    // Pipeline control
    input logic stall,
    input logic flush,

    // Pipeline input
    output logic                     in_ready,
    input  logic                     in_valid,
    input  logic [InstrWidth-1:0]    in_instr,
    input  logic [PhysAddrWidth-1:0] in_pc,
    input  logic                     in_pred_taken,
    input  logic [PhysAddrWidth-1:0] in_pred_target,

    // Pipeline output
    input  logic                        out_ready,
    output logic                        out_valid,
    output logic [PhysAddrWidth-1:0]    out_pc,
    output logic                        out_pred_taken,
    output logic [PhysAddrWidth-1:0]    out_pred_target,
    output logic [DataWidth-1:0]        out_imm,
    output logic [RegFileAddrWidth-1:0] out_rs1_addr, 
    output logic [RegFileAddrWidth-1:0] out_rs2_addr,
    output logic                        out_rd_we,
    output logic [RegFileAddrWidth-1:0] out_rd_addr,
    output logic [1:0]                  out_fu_type,
    output logic [AluOpWidth-1:0]       out_alu_op,
    output logic                        out_alu_src1_sel,
    output logic                        out_alu_src2_sel,
    output logic [BruOpWidth-1:0]       out_bru_op,
    output logic                        out_bru_base_sel,
    output logic [LsuOpWidth-1:0]       out_lsu_op
);

    ///////////////////////
    // Instruction Field //
    ///////////////////////
    wire [6:0] opcode = in_instr[6:0];
    wire [2:0] funct3 = in_instr[14:12];
    wire [6:0] funct7 = in_instr[31:25];
    wire [4:0] rs1    = in_instr[19:15];
    wire [4:0] rs2    = in_instr[24:20];
    wire [4:0] rd     = in_instr[11:7];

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
    wire instr_pause  = (in_instr[31:15] == 17'b0000_0001_0000_00000) && funct3_000 && (in_instr[11:7] == 5'b00000) && rvop_misc_mem;
    wire instr_ecall  = (in_instr[31:15] == 17'b000000000000_00000)   && funct3_000 && (in_instr[11:7] == 5'b00000) && rvop_system;
    wire instr_ebreak = (in_instr[31:15] == 17'b000000000001_00000)   && funct3_000 && (in_instr[11:7] == 5'b00000) && rvop_system;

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
    wire [31:0] imm_i = {{21{in_instr[31]}}, in_instr[30:25], in_instr[24:21], in_instr[20]};
    wire [31:0] imm_s = {{21{in_instr[31]}}, in_instr[30:25], in_instr[11:8], in_instr[7]};
    wire [31:0] imm_b = {{20{in_instr[31]}}, in_instr[7], in_instr[30:25], in_instr[11:8], 1'b0};
    wire [31:0] imm_u = {in_instr[31], in_instr[30:20], in_instr[19:12], 12'd0};
    wire [31:0] imm_j = {{12{in_instr[31]}}, in_instr[19:12], in_instr[20], in_instr[30:25], in_instr[24:21], 1'b0};

    wire [31:0] imm = instr_type_i ? imm_i:
                      instr_type_s ? imm_s:
                      instr_type_b ? imm_b:
                      instr_type_u ? imm_u: imm_j;

    //////////////////////////////////////
    // Decoding of Register File Access //
    //////////////////////////////////////
    wire out_rd_we_next = instr_type_r || instr_type_i || instr_type_u || instr_type_j;

    ///////////////////////
    // Choice of FU Type //
    ///////////////////////
    wire fu_type_alu = rvop_op & rvop_auipc;
    wire fu_type_bru = rvop_jal && rvop_jalr && rvop_branch;
    wire fu_type_lsu = rvop_load && rvop_store;

    wire [0:2] fu_type_onehot = {
        fu_type_alu,
        fu_type_bru,
        fu_type_lsu};

    logic [1:0] out_fu_type_next;

    always_comb begin
        unique case (fu_type_onehot)
            3'b001: out_fu_type_next = 'd0;
            3'b010: out_fu_type_next = 'd1;
            3'b100: out_fu_type_next = 'd2;
        endcase
    end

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

    wire [0:9] alu_op_onehot = {
        alu_op_add,
        alu_op_sub,
        alu_op_slt,
        alu_op_sltu,
        alu_op_xor,
        alu_op_or,
        alu_op_and,
        alu_op_sll,
        alu_op_srl,
        alu_op_sra};

    logic [3:0] out_alu_op_next;

    always_comb begin
        unique case (alu_op_onehot)
            10'b00_0000_0001: out_alu_op_next = 'd0;
            10'b00_0000_0010: out_alu_op_next = 'd1;
            10'b00_0000_0100: out_alu_op_next = 'd2;
            10'b00_0000_1000: out_alu_op_next = 'd3;
            10'b00_0001_0000: out_alu_op_next = 'd4;
            10'b00_0010_0000: out_alu_op_next = 'd5;
            10'b00_0100_0000: out_alu_op_next = 'd6;
            10'b00_1000_0000: out_alu_op_next = 'd7;
            10'b01_0000_0000: out_alu_op_next = 'd8;
            10'b10_0000_0000: out_alu_op_next = 'd9;
        endcase
    end

    wire alu_src1_sel_pc  = instr_auipc;
    wire out_alu_src1_sel_next   = alu_src1_sel_pc ? 'd1: 'd0;

    wire alu_src2_sel_imm = ~instr_type_r;
    wire out_alu_src2_sel_next  = alu_src2_sel_imm ? 'd1: 'd0;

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

    wire [0:6] bru_op_onehot = {
        bru_op_ncond,
        bru_op_beq,
        bru_op_bne,
        bru_op_blt,
        bru_op_bge,
        bru_op_bltu,
        bru_op_bgeu};

    logic [2:0] out_bru_op_next;

    always_comb begin
        unique case (bru_op_onehot)
            7'b000_0001: out_bru_op_next = 'd0;
            7'b000_0010: out_bru_op_next = 'd1;
            7'b000_0100: out_bru_op_next = 'd2;
            7'b000_1000: out_bru_op_next = 'd3;
            7'b001_0000: out_bru_op_next = 'd4;
            7'b010_0000: out_bru_op_next = 'd5;
            7'b100_0000: out_bru_op_next = 'd6;
        endcase
    end

    wire bru_base_sel_pc  = !rvop_jalr;
    wire out_bru_base_sel_next   = bru_base_sel_pc ? 'd1: 'd0;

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

    wire [0:7] lsu_op_onehot = {
        lsu_op_lb,
        lsu_op_lh,
        lsu_op_lw,
        lsu_op_lbu,
        lsu_op_lhu,
        lsu_op_sb,
        lsu_op_sh,
        lsu_op_sw};

    logic [3:0] out_lsu_op_next;

    always_comb begin
        unique case (lsu_op_onehot)
            8'b0000_0001: out_lsu_op_next = 4'b0000;
            8'b0000_0010: out_lsu_op_next = 4'b0001;
            8'b0000_0100: out_lsu_op_next = 4'b0010;
            8'b0000_1000: out_lsu_op_next = 4'b0100;
            8'b0001_0000: out_lsu_op_next = 4'b0101;
            8'b0010_0000: out_lsu_op_next = 4'b1000;
            8'b0100_0000: out_lsu_op_next = 4'b1001;
            8'b1000_0000: out_lsu_op_next = 4'b1010;
        endcase
    end

    //////////////
    // Pipeline //
    //////////////
    assign in_ready = rst_n && !stall && (out_ready || !out_valid);

    wire pipe_le = in_ready && in_valid;

    wire out_valid_next = !flush && in_valid;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= '0;

            out_pc <= '0;

            out_pred_taken  <= '0;
            out_pred_target <= '0;

            out_rs1_addr <= '0;
            out_rs2_addr <= '0;

            out_imm <= '0;

            out_rd_we   <= '0;
            out_rd_addr <= '0;

            out_fu_type <= '0;

            out_alu_op       <= '0;
            out_alu_src1_sel <= '0;
            out_alu_src2_sel <= '0;

            out_bru_op       <= '0;
            out_bru_base_sel <= '0;

            out_lsu_op <= '0;
        end else if (pipe_le) begin
            out_valid <= out_valid_next;

            out_pc <= in_pc;

            out_pred_taken  <= in_pred_taken;
            out_pred_target <= in_pred_target;

            out_rs1_addr <= rs1;
            out_rs2_addr <= rs2;

            out_imm <= imm;

            out_rd_we   <= out_rd_we_next;
            out_rd_addr <= rd;

            out_fu_type <= out_fu_type_next;

            out_alu_op       <= out_alu_op_next;
            out_alu_src1_sel <= out_alu_src1_sel_next;
            out_alu_src2_sel <= out_alu_src2_sel_next;

            out_bru_op       <= out_bru_op_next;
            out_bru_base_sel <= out_bru_base_sel_next;

            out_lsu_op <= out_lsu_op_next;
        end
    end

endmodule
