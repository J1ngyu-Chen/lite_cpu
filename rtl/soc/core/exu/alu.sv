/*
    0000 nop
    0001 add  
    0010 sub
    0011 slt
    0100 sltu
    0101 xor
    0110 or
    0111 and
    1000 sll
    1001 srl
    1010 sra
 */

module alu 
    import data_pkg::DataWidth;
    import alu_pkg::ShamtWidth;
#(
    localparam OpWidth = 4 
) (
    input  logic [OpWidth-1:0]   op,
    input  logic [DataWidth-1:0] src1,
    input  logic [DataWidth-1:0] src2,
    
    output logic [DataWidth-1:0] rslt
);

    always_comb begin
        unique case (op)
            'd0: rslt = src1 + src2;
            'd1: rslt = src1 - src2;
            'd2: rslt = {{(DataWidth-1){1'b0}}, $signed(src1) < $signed(src2)};
            'd3: rslt = {31'd0, src1 < src2};
            'd4: rslt = src1 ^ src2;
            'd5: rslt = src1 | src2;
            'd6: rslt = src1 & src2;
            'd7: rslt = src1 << src2;
            'd8: rslt = src1 >> src2;
            'd9: rslt = {$signed(src1) >>> src2[ShamtWidth-1:0]};
            default: rslt = 'X;
        endcase
    end

endmodule
