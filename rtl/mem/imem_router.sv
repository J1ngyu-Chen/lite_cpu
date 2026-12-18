module imem_router (
    output logic imem_req_ready,
    input  logic imem_req_valid,

    input  logic imem_rsp_ready,
    output logic imem_rsp_valid,


    input logic device_id,
    
    input  logic ibram_adapter_req_ready,
    output logic ibram_adapter_req_valid,

    output logic ibram_adapter_rsp_ready,
    input  logic ibram_adapter_rsp_valid
);

    logic device_adapter_req_ready;
    logic device_adapter_rsp_valid;

    assign imem_req_ready = device_adapter_req_ready;
    assign imem_rsp_valid = device_adapter_rsp_valid;

    assign device_adapter_req_ready = ibram_adapter_req_ready;
    assign device_adapter_rsp_valid = ibram_adapter_rsp_valid;

    assign ibram_adapter_req_valid = (device_id == 'd0) && imem_req_valid;
    assign ibram_adapter_rsp_ready = imem_rsp_ready;

endmodule
