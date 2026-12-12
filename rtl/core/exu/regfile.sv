`include "../../define.svh"

module regfile(
    input logic clk,
    input logic rst_n,

    input logic        we,
    input logic [4:0]  waddr,
    input logic [31:0] wdata,

    input  logic [4:0]  raddr1,
    output logic [31:0] rdata1,

    input  logic [4:0]  raddr2,
    output logic [31:0] rdata2,

    input  logic [4:0]  raddr_spec,
    output logic [31:0] rdata_spec
);

    logic [31:0] data[31:0];

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1)
        begin : generate_block
            if (i == 0) 
            begin : x0
                assign data[0] = 32'd0;
            end
            else begin : common
                wire le = we & (waddr == i);
                always_ff @(posedge clk or negedge rst_n) begin
                    if (!rst_n) begin
                        data[i] <= '0;
                    end else if (le) begin
                        data[i] <= wdata;
                    end
                end
            end
        end
    endgenerate

    assign rdata1     = data[raddr1];
    assign rdata2     = data[raddr2];
    assign rdata_spec = data[raddr_spec];

endmodule
