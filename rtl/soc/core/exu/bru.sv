/*
    000 nocnd
    001 beq
    010 bne
    011 blt
    100 bge
    101 bltu
    110 bgeu
*/

module bru
    import data_pkg::DataWidth;
    import addr_pkg::PhysAddrWidth;
#(
    localparam OpWidth = 3
) (
    input logic [OpWidth-1:0]       op,
    input logic [DataWidth-1:0]     cmp1,
    input logic [DataWidth-1:0]     cmp2,
    input logic [PhysAddrWidth-1:0] pc,
    input logic [PhysAddrWidth-1:0] base,
    input logic [PhysAddrWidth-1:0] offset,

    output logic [PhysAddrWidth-1:0] pc_seq,
    output logic                     taken,
    output logic [PhysAddrWidth-1:0] target
);

    assign pc_seq = pc + 'd4;

    always_comb begin
        unique case (op)
            'd0: taken = '1;
            'd1: taken = cmp1 == cmp2;
            'd2: taken = cmp1 != cmp2;
            'd3: taken = $signed(cmp1) < $signed(cmp2);
            'd4: taken = $signed(cmp1) >= $signed(cmp2);
            'd5: taken = cmp1 < cmp2;
            'd6: taken = cmp1 >= cmp2;
            default: taken = 'X;
        endcase
    end

    assign target = base + offset;
    
endmodule
