module fifo_async #(
    parameter Depth,
    parameter DataWidth = 32,
    
    localparam PtrWidth   = $clog2(Depth),
    localparam CountWidth = $clog2(Depth + 1)
) (
    input logic clk,
    input logic rst_n,

    output logic                 in_ready,
    input  logic                 in_valid,
    input  logic [DataWidth-1:0] in_data,

    input  logic                 out_ready,
    output logic                 out_valid,    
    output logic [DataWidth-1:0] out_data
);

    localparam MaxAddr = Depth - 1;

    logic [DataWidth-1:0] data[0:Depth-1];

    logic [PtrWidth-1:0] head_ptr;
    logic [PtrWidth-1:0] tail_ptr;

    logic [CountWidth-1:0] count;

    wire full  = (count == Depth);
    wire empty = (count == 'd0);

    assign in_ready  = rst_n && (!full || out_ready);
    assign out_valid = rst_n && !empty;

    wire in_fire  = in_ready  && in_valid;
    wire out_fire = out_ready && out_valid;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            head_ptr <= '0;
            tail_ptr <= '0;
            count    <= '0;
        end else begin
            if (in_fire) begin
                head_ptr <= (head_ptr == MaxAddr) ? '0 : head_ptr + 'd1;
            end
            
            if (out_fire) begin
                tail_ptr <= (tail_ptr == MaxAddr) ? '0 : tail_ptr + 'd1;
            end

            unique case ({in_fire, out_fire})
                2'b10:   count <= count + 'd1;
                2'b01:   count <= count - 'd1;
                default: count <= count;
            endcase
        end 
    end

    always_ff @(posedge clk) begin
        if (in_fire) begin
            data[head_ptr] <= in_data;
        end
    end

    assign out_data = data[tail_ptr];

endmodule
