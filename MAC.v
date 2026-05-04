`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.04.2026 10:48:01
// Design Name: 
// Module Name: MAC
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


module MAC #(
    parameter BW = 8,
    parameter AW = 32
)(
    input clk,
    input reset,
    input control,

    input [BW-1:0] data_in,
    input [BW-1:0] wt_in,

    output reg [BW-1:0] data_out,
    output reg [BW-1:0] wt_out,
    output reg [AW-1:0] acc_out
);

    always @(posedge clk) begin
        if (reset) begin
            data_out <= 0;
            wt_out   <= 0;
            acc_out  <= 0;
        end else begin
            // propagate wave
            data_out <= data_in;
            wt_out   <= wt_in;

            // accumulate only during compute phase
            if (control == 0)
                acc_out <= acc_out + data_in * wt_in;
        end
    end

endmodule
