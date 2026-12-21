module bram #(
    parameter AddrWidth,
    parameter DataWidth = 32,

    localparam int ByteWidth = 8,
    localparam int DataBytes = DataWidth / ByteWidth
) (
    input logic clk,
    input logic en,

    input  logic [AddrWidth-1:0] addr,
    output logic [DataWidth-1:0] rdata,
    input  logic                 we,
    input  logic [DataBytes-1:0] wstrb,
    input  logic [DataWidth-1:0] wdata
);

    localparam int Depth = 2 ** AddrWidth;
    
    logic [DataWidth-1:0] mem[0:Depth-1];

    always_ff @(posedge clk) begin
        if (en) begin
            rdata <= mem[addr];
     
            if (we) begin
                for (int i = 0; i < DataBytes; i++) begin
                    if (wstrb[i]) begin
                        mem[addr][i * ByteWidth +: ByteWidth] <= wdata[i * ByteWidth +: ByteWidth];
                    end
                end                
            end
        end   
    end

endmodule
