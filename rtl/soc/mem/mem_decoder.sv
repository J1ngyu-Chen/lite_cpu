module mem_decoder #(
    parameter PhysAddrWidth  = 32,
    parameter DeviceIdWidth  = 1,
    parameter LocalAddrWidth = 18
) (
    input logic [PhysAddrWidth-1:0] phys_addr,

    output logic [DeviceIdWidth-1:0]  device_id,
    output logic [LocalAddrWidth-1:0] local_addr
);

    localparam OffsetWidth = LocalAddrWidth;
    localparam RegionWidth = PhysAddrWidth - OffsetWidth;
    
    wire [RegionWidth-1:0] region = phys_addr[PhysAddrWidth-1:OffsetWidth];
    wire [OffsetWidth-1:0] offset = phys_addr[OffsetWidth-1:0];

    assign device_id  = region[DeviceIdWidth-1:0];
    assign local_addr = offset;

endmodule
