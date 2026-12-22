module regfile
    import config_pkg::*;
(
    input logic clk,
    input logic rst_n,

    input logic                         we,
    input logic [RegFileAddrWidth-1:0]  waddr,
    input logic [DataWidth-1:0]         wdata,

    input  logic [RegFileAddrWidth-1:0] raddr1,
    output logic [DataWidth-1:0]        rdata1,

    input  logic [RegFileAddrWidth-1:0] raddr2,
    output logic [DataWidth-1:0]        rdata2,

    input  logic [RegFileAddrWidth-1:0] raddr_spec,
    output logic [DataWidth-1:0]        rdata_spec

`ifdef DEBUG
    ,
    output logic [DataWidth-1:0] debug_regfile[0:31]
`endif
);

    logic [DataWidth-1:0] data[0:RegFileSize-1];

    generate
        for (genvar  i = 0; i < RegFileSize; i++)
        begin : generate_block
            if (i == 0) 
            begin : x0
                assign data[0] = 'd0;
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

`ifdef DEBUG
    assign debug_regfile = data;
`endif

endmodule
