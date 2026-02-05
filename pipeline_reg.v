module pipeline_reg #(
    parameter int DATA_WIDTH = 32
) (
    input  logic                   clk,
    input  logic                   rst_n,

    // Input interface
    input  logic                   in_valid,
    output logic                   in_ready,
    input  logic [DATA_WIDTH-1:0]   in_data,

    // Output interface
    output logic                   out_valid,
    input  logic                   out_ready,
    output logic [DATA_WIDTH-1:0]   out_data
);

    // ------------------------------------------------------------------
    // Ready/valid logic
    //
    // The register can accept new data if:
    //  - It is currently empty, OR
    //  - The downstream is ready to consume the current data
    // ------------------------------------------------------------------
    assign in_ready = ~out_valid || out_ready;

    // ------------------------------------------------------------------
    // Sequential storage
    // ------------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            out_data  <= '0;
        end
        else begin
            // Load new data when both sides handshake
            if (in_valid && in_ready) begin
                out_valid <= 1'b1;
                out_data  <= in_data;
            end
            // Clear valid when downstream consumes data and no new data arrives
            else if (out_valid && out_ready) begin
                out_valid <= 1'b0;
            end
        end
    end
assert property (@(posedge clk) in_valid && !in_ready |-> out_valid);
endmodule

