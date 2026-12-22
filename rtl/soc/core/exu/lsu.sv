/*
    0000 lb
    0001 lh
    0010 lw
    0100 lbu
    0101 lhu
    1000 sb
    1001 sh
    1010 sw
*/

module lsu
    import config_pkg::*;
(
    // Pipeline control
    input logic flush,
    input logic stall,

    output logic                     in_ready,
    input  logic                     in_valid,
    input  logic [LsuOpWidth-1:0]    in_op,
    input  logic [PhysAddrWidth-1:0] in_base,
    input  logic [PhysAddrWidth-1:0] in_offset,
    input  logic [DataWidth-1:0]     in_sdata,

    input  logic                 out_ready,
    output logic                 out_valid,
    output logic [DataWidth-1:0] out_ldata,
    
    // Memory interface
    input  logic                     mem_req_ready,
    output logic                     mem_req_valid,
    output logic [PhysAddrWidth-1:0] mem_req_addr,
    output logic                     mem_req_we,
    output logic [DataWidth-1:0]     mem_req_wdata,
    output logic [DataBytes-1:0]     mem_req_wstrb,
    input  logic                     mem_rsp_valid,
    output logic                     mem_rsp_ready,
    input  logic [DataWidth-1:0]     mem_rsp_rdata,
    input  logic                     mem_rsp_error
);

    wire op_sb  = (in_op == 4'b1000);
    wire op_sh  = (in_op == 4'b1001);
    wire op_sw  = (in_op == 4'b1010);

    assign in_ready = !stall && mem_req_ready;
    assign mem_req_valid = !flush && in_valid;

    assign mem_rsp_ready = out_ready;
    assign out_valid = mem_rsp_valid;

    assign mem_req_addr = in_base + in_offset;

    assign mem_req_wdata = in_sdata << (mem_req_addr[1:0] << ByteWidth);

    assign mem_req_we = op_sb || op_sh || op_sw;

    always_comb begin
        unique case (in_op)
            4'b1000:  mem_req_wstrb = 4'b0001 << mem_req_addr[1:0];
            4'b1001:  mem_req_wstrb = 4'b0011 << mem_req_addr[1:0];
            4'b1010:  mem_req_wstrb = 4'b1111;
            default:  mem_req_wstrb = 4'b0000;
        endcase
    end

    always_comb begin
        unique case (in_op)
            4'b0000: out_ldata = {{24{mem_rsp_rdata[7]}}, mem_rsp_rdata[7:0]};
            4'b0001: out_ldata = {{16{mem_rsp_rdata[15]}}, mem_rsp_rdata[15:0]};
            4'b0010: out_ldata = mem_rsp_rdata[31:0];
            4'b0100: out_ldata = {24'd0, mem_rsp_rdata[7:0]};
            4'b0101: out_ldata = {16'd0, mem_rsp_rdata[15:0]};
            default: out_ldata = '0;
        endcase
    end

endmodule
