module ifdec
  import config_pkg::*;
(
    input logic [InstrWidth-1:0] instr,

    output logic rvop_jal,
    output logic rvop_jalr,
    output logic rvop_branch,

    output logic [RegFileAddrWidth-1:0] rs1_addr,
    
    output logic [DataWidth-1:0] imm
);

    wire [6:0] opcode = instr[6:0];
    wire [4:0] rs1    = instr[19:15];

    wire opcode_1_0_11 = opcode[1:0] == 2'b11;

    wire opcode_4_2_000 = opcode[4:2] == 3'b000;
    wire opcode_4_2_001 = opcode[4:2] == 3'b001;
    wire opcode_4_2_011 = opcode[4:2] == 3'b011;

    wire opcode_6_5_11 = opcode[6:5] == 2'b11;

    assign rvop_branch  = opcode_6_5_11 && opcode_4_2_000 && opcode_1_0_11;
    assign rvop_jalr    = opcode_6_5_11 && opcode_4_2_001 && opcode_1_0_11;
    assign rvop_jal     = opcode_6_5_11 && opcode_4_2_011 && opcode_1_0_11;

    wire instr_type_b = rvop_branch;

    wire [31:0] imm_b = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_j = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:25], instr[24:21], 1'b0};

    assign rs1_addr = rs1; 

    assign imm = instr_type_b ? imm_b : imm_j;
    
endmodule
