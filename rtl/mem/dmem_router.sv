module dmem_router (
    input logic clk,
    input logic rst_n,

    output logic dmem_req_ready,
    input  logic dmem_req_valid,

    input  logic dmem_rsp_ready,
    output logic dmem_rsp_valid,

    input logic device_id,
    

    input  logic dbram_adapter_req_ready,
    output logic dbram_adapter_req_valid,

    output logic dbram_adapter_rsp_ready,
    input  logic dbram_adapter_rsp_valid
);

    logic queue_in_ready;
    logic queue_in_valid;

    logic queue_out_ready;
    logic queue_out_valid;
    logic queue_out_device_id;

    logic device_adapter_req_ready;
    logic device_adapter_rsp_valid;

    fifo_async #(
        .Depth    (4),
        .DataWidth(1)
    ) queue_device_id (
        .clk      (clk),
        .rst_n    (rst_n),
        .in_ready (queue_in_ready),
        .in_valid (queue_in_valid),
        .in_data  (device_id),
        .out_ready(queue_out_ready),
        .out_valid(queue_out_valid),
        .out_data (queue_out_device_id)
    );

    assign dmem_req_ready = device_adapter_req_ready && queue_in_ready;
    assign dmem_rsp_valid = device_adapter_rsp_valid;

    assign queue_in_valid  = device_adapter_req_ready && dmem_req_valid;
    assign queue_out_ready = device_adapter_rsp_valid && dmem_rsp_ready;

    assign device_adapter_req_ready = dbram_adapter_req_ready;
    assign device_adapter_rsp_valid = dbram_adapter_rsp_valid;

    assign dbram_adapter_req_valid = (device_id == 'd1) && queue_in_ready && dmem_req_valid;
    assign dbram_adapter_rsp_ready = (queue_out_device_id == 'd1) && queue_out_valid && dmem_rsp_ready;

endmodule
