// Use 256 KiB BRAM for instructions, 256 KiB BRAM for data.
// Local address width is 18. Bits above Bit 17 are field for selection. 

module soc (
    input logic clk,
    input logic rst_n,
    output logic [31:0] debug_pc
);

    localparam DataWidth = 32;
    localparam ByteWidth = 8;
    localparam DataBytes = DataWidth / ByteWidth;

    localparam PhysAddrWidth  = 32;
    localparam DeviceIdWidth  = 1;
    localparam LocalAddrWidth = 18;
    localparam IBramAddrWidth = 16;
    localparam DBramAddrWidth = 16;

    // I-Memory interface
    logic        imem_req_ready;
    logic        imem_req_valid;
    logic [31:0] imem_req_addr;

    logic        imem_rsp_ready;
    logic        imem_rsp_valid;
    logic [31:0] imem_rsp_rdata;
    logic        imem_rsp_error; 

    // D-Memory interface
    logic        dmem_req_ready;
    logic        dmem_req_valid;
    logic [31:0] dmem_req_addr;
    logic        dmem_req_we;
    logic [31:0] dmem_req_wdata;
    logic [3:0]  dmem_req_wstrb;

    logic        dmem_rsp_valid;
    logic        dmem_rsp_ready;
    logic [31:0] dmem_rsp_rdata;
    logic        dmem_rsp_error;

    logic                      ibram_clk;
    logic                      ibram_en;
    logic [IBramAddrWidth-1:0] ibram_addr;
    logic [DataWidth-1:0]      ibram_rdata;
    logic                      ibram_we;
    logic [DataBytes-1:0]      ibram_wstrb;
    logic [DataWidth-1:0]      ibram_wdata;

    logic                      dbram_clk;
    logic                      dbram_en;
    logic [DBramAddrWidth-1:0] dbram_addr;
    logic [DataWidth-1:0]      dbram_rdata;
    logic                      dbram_we;
    logic [DataBytes-1:0]      dbram_wstrb;
    logic [DataWidth-1:0]      dbram_wdata;

    assign debug_pc = imem_req_addr;

    core core (
        .clk           (clk),
        .rst_n         (rst_n),
        .imem_req_ready(imem_req_ready),
        .imem_req_valid(imem_req_valid),
        .imem_req_addr (imem_req_addr),
        .imem_rsp_ready(imem_rsp_ready),
        .imem_rsp_valid(imem_rsp_valid),
        .imem_rsp_rdata(imem_rsp_rdata),
        .imem_rsp_error(imem_rsp_error),
        .dmem_req_ready(dmem_req_ready),
        .dmem_req_valid(dmem_req_valid),
        .dmem_req_addr (dmem_req_addr),
        .dmem_req_we   (dmem_req_we),
        .dmem_req_wdata(dmem_req_wdata),
        .dmem_req_wstrb(dmem_req_wstrb),
        .dmem_rsp_valid(dmem_rsp_valid),
        .dmem_rsp_ready(dmem_rsp_ready),
        .dmem_rsp_rdata(dmem_rsp_rdata),
        .dmem_rsp_error(dmem_rsp_error)
    );

    mem_interconnect #(
        .DataWidth     (DataWidth),
        .PhysAddrWidth (PhysAddrWidth),
        .DeviceIdWidth (DeviceIdWidth),
        .LocalAddrWidth(LocalAddrWidth),
        .IBramAddrWidth(IBramAddrWidth),
        .DBramAddrWidth(DBramAddrWidth)
    ) mem_interconnect (
        .clk           (clk),
        .rst_n         (rst_n),
        .imem_req_ready(imem_req_ready),
        .imem_req_valid(imem_req_valid),
        .imem_req_addr (imem_req_addr),
        .imem_rsp_ready(imem_rsp_ready),
        .imem_rsp_valid(imem_rsp_valid),
        .imem_rsp_rdata(imem_rsp_rdata),
        .imem_rsp_error(imem_rsp_error),
        .dmem_req_ready(dmem_req_ready),
        .dmem_req_valid(dmem_req_valid),
        .dmem_req_addr (dmem_req_addr),
        .dmem_req_we   (dmem_req_we),
        .dmem_req_wdata(dmem_req_wdata),
        .dmem_req_wstrb(dmem_req_wstrb),
        .dmem_rsp_valid(dmem_rsp_valid),
        .dmem_rsp_ready(dmem_rsp_ready),
        .dmem_rsp_rdata(dmem_rsp_rdata),
        .dmem_rsp_error(dmem_rsp_error),
        .ibram_clk     (ibram_clk),
        .ibram_en      (ibram_en),
        .ibram_addr    (ibram_addr),
        .ibram_rdata   (ibram_rdata),
        .ibram_we      (ibram_we),
        .ibram_wstrb   (ibram_wstrb),
        .ibram_wdata   (ibram_wdata),
        .dbram_clk     (dbram_clk),
        .dbram_en      (dbram_en),
        .dbram_addr    (dbram_addr),
        .dbram_rdata   (dbram_rdata),
        .dbram_we      (dbram_we),
        .dbram_wstrb   (dbram_wstrb),
        .dbram_wdata   (dbram_wdata)
    );

    bram #(
        .AddrWidth(IBramAddrWidth),
        .DataWidth(DataWidth)
    ) ibram (
        .clk  (ibram_clk),
        .en   (ibram_en),
        .addr (ibram_addr),
        .rdata(ibram_rdata),
        .we   (ibram_we),
        .wstrb(ibram_wstrb),
        .wdata(ibram_wdata)
    );

    bram #(
        .AddrWidth(DBramAddrWidth),
        .DataWidth(DataWidth)
    ) dbram (
        .clk  (dbram_clk),
        .en   (dbram_en),
        .addr (dbram_addr),
        .rdata(dbram_rdata),
        .we   (dbram_we),
        .wstrb(dbram_wstrb),
        .wdata(dbram_wdata)
    );
    
endmodule
