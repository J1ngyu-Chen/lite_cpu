module dbram_adapter #(
    parameter  LocalAddrWidth = 18,
    parameter  DBramAddrWidth = 16,
    parameter  DataWidth      = 32,

    localparam ByteWidth = 8,
    localparam DataBytes = DataWidth / ByteWidth
) (
    input logic clk,
    input logic rst_n,
    
    output logic                      req_ready,
    input  logic                      req_valid,
    input  logic [LocalAddrWidth-1:0] req_addr,
    input  logic                      req_we,
    input  logic [DataBytes-1:0]      req_wstrb,
    input  logic [DataWidth-1:0]      req_wdata,

    input  logic                      rsp_ready,
    output logic                      rsp_valid,
    output logic [DataWidth-1:0]      rsp_rdata,
    output logic                      rsp_error,


    output logic                      dbram_clk,
    output logic                      dbram_en,

    output logic [DBramAddrWidth-1:0] dbram_addr,
    input  logic [DataWidth-1:0]      dbram_rdata,
    output logic                      dbram_we,
    output logic [DataBytes-1:0]      dbram_wstrb,
    output logic [DataWidth-1:0]      dbram_wdata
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

    assign dbram_clk   = clk;
    assign dbram_en    = req_fire;
    assign dbram_addr  = req_addr[2 +: DBramAddrWidth];
    assign rsp_rdata   = dbram_rdata;
    assign dbram_we    = req_we;
    assign dbram_wstrb = req_wstrb;
    assign dbram_wdata = req_wdata;

endmodule
