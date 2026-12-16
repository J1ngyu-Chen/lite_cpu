module mem_decoder #(
    parameter PhysAddrWidth  = 32,
    parameter OffsetWidth    = 18
) (
    input logic [PhysAddrWidth-1:0] phys_addr,

    output logic ibram_sel,
    output logic dbram_sel,

    output logic [OffsetWidth-1:0] local_addr
);

    localparam RegionWidth  = PhysAddrWidth - OffsetWidth;

    wire [RegionWidth-1:0] region = phys_addr[PhysAddrWidth-1:OffsetWidth];
    wire [OffsetWidth-1:0] offset = phys_addr[OffsetWidth-1:0];

    assign ibram_sel  = (region == 'd0) ? '1: '0;
    assign dbram_sel  = (region == 'd1) ? '1: '0;
    
    assign local_addr = offset;

endmodule
