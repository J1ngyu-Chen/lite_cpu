module mem_interconnect #(
    parameter  DataWidth = 32,
    parameter PhysAddrWidth = 32,
    parameter DeviceIdWidth = 1,
    parameter LocalAddrWidth = 18,
    parameter IBramAddrWidth = 16,
    parameter DBramAddrWidth = 16,

    localparam ByteWidth = 8,
    localparam DataBytes = DataWidth / ByteWidth
) (
    input logic clk,
    input logic rst_n,

    // I-Memory interface
    output logic                     imem_req_ready,
    input  logic                     imem_req_valid,
    input  logic [PhysAddrWidth-1:0] imem_req_addr,

    input  logic                     imem_rsp_ready,
    output logic                     imem_rsp_valid,
    output logic [DataWidth-1:0]     imem_rsp_rdata,
    output logic                     imem_rsp_error, 

    // D-Memory interface
    output logic                     dmem_req_ready,
    input  logic                     dmem_req_valid,
    input  logic [PhysAddrWidth-1:0] dmem_req_addr,
    input  logic                     dmem_req_we,
    input  logic [DataWidth-1:0]     dmem_req_wdata,
    input  logic [DataBytes-1:0]     dmem_req_wstrb,

    output logic                     dmem_rsp_valid,
    input  logic                     dmem_rsp_ready,
    output logic [DataWidth-1:0]     dmem_rsp_rdata,
    output logic                     dmem_rsp_error,

    // I-BRAM
    output logic                      ibram_clk,
    output logic                      ibram_en,

    output logic [IBramAddrWidth-1:0] ibram_addr,
    input  logic [DataWidth-1:0]      ibram_rdata,
    output logic                      ibram_we,
    output logic [DataBytes-1:0]      ibram_wstrb,
    output logic [DataWidth-1:0]      ibram_wdata,

    // D-BRAM
    output logic                      dbram_clk,
    output logic                      dbram_en,

    output logic [DBramAddrWidth-1:0] dbram_addr,
    input  logic [DataWidth-1:0]      dbram_rdata,
    output logic                      dbram_we,
    output logic [DataBytes-1:0]      dbram_wstrb,
    output logic [DataWidth-1:0]      dbram_wdata

);

    logic [DeviceIdWidth-1:0]  imem_device_id;
    logic [LocalAddrWidth-1:0] imem_local_addr;

    logic imem_ibram_adapter_req_ready;
    logic imem_ibram_adapter_req_valid;

    logic imem_ibram_adapter_rsp_ready;
    logic imem_ibram_adapter_rsp_valid;

    logic [DeviceIdWidth-1:0]  dmem_device_id;
    logic [LocalAddrWidth-1:0] dmem_local_addr;

    logic dmem_dbram_adapter_req_ready;
    logic dmem_dbram_adapter_req_valid;

    logic dmem_dbram_adapter_rsp_ready;
    logic dmem_dbram_adapter_rsp_valid;

    mem_decoder #(
        .PhysAddrWidth (32),
        .DeviceIdWidth (1),
        .LocalAddrWidth(18)
    ) imem_decoder (
        .phys_addr (imem_req_addr),
        .device_id (imem_device_id),
        .local_addr(imem_local_addr)
    );

    imem_router imem_router (
        .imem_req_ready         (imem_req_ready),
        .imem_req_valid         (imem_req_valid),
        .imem_rsp_ready         (imem_rsp_ready),
        .imem_rsp_valid         (imem_rsp_valid),
        .device_id              (imem_device_id),
        .ibram_adapter_req_ready(imem_ibram_adapter_req_ready),
        .ibram_adapter_req_valid(imem_ibram_adapter_req_valid),
        .ibram_adapter_rsp_ready(imem_ibram_adapter_rsp_ready),
        .ibram_adapter_rsp_valid(imem_ibram_adapter_rsp_valid)
    );

    ibram_adapter #(
        .IBramAddrWidth(DBramAddrWidth),
        .DataWidth     (DataWidth)
    ) ibram_adapter (
        .clk        (clk),
        .rst_n      (rst_n),
        .req_ready  (imem_ibram_adapter_req_ready),
        .req_valid  (imem_ibram_adapter_req_valid),
        .req_addr   (imem_local_addr),
        .rsp_ready  (imem_ibram_adapter_rsp_ready),
        .rsp_valid  (imem_ibram_adapter_rsp_valid),
        .rsp_rdata  (imem_rsp_rdata),
        .rsp_error  (imem_rsp_error),
        .ibram_clk  (ibram_clk),
        .ibram_en   (ibram_en),
        .ibram_addr (ibram_addr),
        .ibram_rdata(ibram_rdata),
        .ibram_we   (ibram_we),
        .ibram_wstrb(ibram_wstrb),
        .ibram_wdata(ibram_wdata)
    );

    mem_decoder #(
        .PhysAddrWidth (32),
        .DeviceIdWidth (1),
        .LocalAddrWidth(18)
    ) dmem_decoder (
        .phys_addr (dmem_req_addr),
        .device_id (dmem_device_id),
        .local_addr(dmem_local_addr)
    );

    dmem_router dmem_router (
        .clk                    (clk),
        .rst_n                  (rst_n),

        .dmem_req_ready         (dmem_req_ready),
        .dmem_req_valid         (dmem_req_valid),
        .dmem_rsp_ready         (dmem_rsp_ready),
        .dmem_rsp_valid         (dmem_rsp_valid),

        .device_id              (dmem_device_id),

        .dbram_adapter_req_ready(dmem_dbram_adapter_req_ready),
        .dbram_adapter_req_valid(dmem_dbram_adapter_req_valid),
        .dbram_adapter_rsp_ready(dmem_dbram_adapter_rsp_ready),
        .dbram_adapter_rsp_valid(dmem_dbram_adapter_rsp_valid)
    );

    dbram_adapter #(
        .DBramAddrWidth(DBramAddrWidth),
        .DataWidth     (DataWidth)
     ) dbram_adapter (
        .clk        (clk),
        .rst_n      (rst_n),

        .req_ready  (dmem_dbram_adapter_req_ready),
        .req_valid  (dmem_dbram_adapter_req_valid),
        .req_addr   (dmem_local_addr),
        .req_we     (dmem_req_we),
        .req_wstrb  (dmem_req_wstrb),
        .req_wdata  (dmem_req_wdata),
        .rsp_ready  (dmem_dbram_adapter_rsp_ready),
        .rsp_valid  (dmem_dbram_adapter_rsp_valid),
        .rsp_rdata  (dmem_rsp_rdata),
        .rsp_error  (dmem_rsp_error),

        .dbram_clk  (dbram_clk),
        .dbram_en   (dbram_en),
        .dbram_addr (dbram_addr),
        .dbram_rdata(dbram_rdata),
        .dbram_we   (dbram_we),
        .dbram_wstrb(dbram_wstrb),
        .dbram_wdata(dbram_wdata)
    );
    
endmodule
