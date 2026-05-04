`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.04.2026 10:54:54
// Design Name: 
// Module Name: MMU
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module MMU #(
    parameter N = 4,
    parameter BW = 8,
    parameter AW = 32
)(
    input clk,
    input reset,
    input control,

    // streaming inputs
    input [BW*N-1:0] data_in,   // left edge (rows)
    input [BW*N-1:0] wt_in,     // top edge (columns)

    // full matrix output
    output [AW*N*N-1:0] acc_out
);

    // Internal buses
    wire [BW-1:0] data_bus [0:N][0:N-1];
    wire [BW-1:0] wt_bus   [0:N-1][0:N];
    wire [AW-1:0] acc_bus  [0:N-1][0:N-1];

    genvar i, j;

    //-------------------------------
    // Load boundary inputs
    //-------------------------------

    // Left boundary (data)
    generate
        for (i = 0; i < N; i = i + 1) begin
            assign data_bus[i][0] = data_in[(i*BW)+:BW];
        end
    endgenerate

    // Top boundary (weights)
    generate
        for (j = 0; j < N; j = j + 1) begin
            assign wt_bus[0][j] = wt_in[(j*BW)+:BW];
        end
    endgenerate

    //-------------------------------
    // Systolic MAC grid
    //-------------------------------
    generate
        for (i = 0; i < N; i = i + 1) begin
            for (j = 0; j < N; j = j + 1) begin

                MAC mac_inst (
                    .clk(clk),
                    .reset(reset),
                    .control(control),

                    .data_in(data_bus[i][j]),
                    .wt_in(wt_bus[i][j]),

                    .data_out(data_bus[i][j+1]),   // → RIGHT
                    .wt_out(wt_bus[i+1][j]),       // ↓ DOWN

                    .acc_out(acc_bus[i][j])
                );

            end
        end
    endgenerate

    //-------------------------------
    // Flatten output matrix
    //-------------------------------
    generate
        for (i = 0; i < N; i = i + 1) begin
            for (j = 0; j < N; j = j + 1) begin
                assign acc_out[(i*N + j)*AW +: AW] = acc_bus[i][j];
            end
        end
    endgenerate

endmodule
