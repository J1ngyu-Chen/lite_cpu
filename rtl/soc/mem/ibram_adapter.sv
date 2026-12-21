module ibram_adapter #(
    parameter LocalAddrWidth = 18,
    parameter IBramAddrWidth = 16,
    parameter DataWidth      = 32,

    localparam ByteWidth = 8,
    localparam DataBytes = DataWidth / ByteWidth
) (
    input logic clk,
    input logic rst_n,

    output logic                      req_ready,
    input  logic                      req_valid,
    input  logic [LocalAddrWidth-1:0] req_addr,

    input  logic                      rsp_ready,
    output logic                      rsp_valid,
    output logic [DataWidth-1:0]      rsp_rdata,
    output logic                      rsp_error,


    output logic                      ibram_clk,
    output logic                      ibram_en,

    output logic [IBramAddrWidth-1:0] ibram_addr,
    input  logic [DataWidth-1:0]      ibram_rdata,
    output logic                      ibram_we,
    output logic [DataBytes-1:0]      ibram_wstrb,
    output logic [DataWidth-1:0]      ibram_wdata
);

    wire req_fire = req_ready && req_valid;
    wire rsp_fire = rsp_ready && rsp_valid;

    assign req_ready = rst_n && (rsp_ready || !rsp_valid);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rsp_valid <= '0;
        end else if (req_fire) begin
            rsp_valid <= '1;
        end else if (rsp_fire) begin
            rsp_valid <= '0;
        end
    end

    assign rsp_error = '0;

    assign ibram_clk   = clk;
    assign ibram_en    = req_fire;
    assign ibram_addr  = req_addr[2 +: IBramAddrWidth];
    assign rsp_rdata   = ibram_rdata;
    assign ibram_we    = '0;
    assign ibram_wstrb = '0;
    assign ibram_wdata = '0;

endmodule
