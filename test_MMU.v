/*`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.04.2026 11:08:30
// Design Name: 
// Module Name: test_MMU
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

module test_MMU;

    parameter N = 4;
    parameter BW = 8;
    parameter AW = 32;

    reg clk;
    reg reset;
    reg control;

    reg [BW*N-1:0] data_in;
    reg [BW*N-1:0] wt_in;

    wire [AW*N*N-1:0] acc_out;

    MMU uut (
        .clk(clk),
        .reset(reset),
        .control(control),
        .data_in(data_in),
        .wt_in(wt_in),
        .acc_out(acc_out)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin
        clk = 0;
        reset = 1;
        control = 1;

        data_in = 0;
        wt_in   = 0;

        #20;
        reset = 0;

        //-----------------------------------
        // Example matrices
        //-----------------------------------
        // A =
        // 1 2 3 4
        // 5 6 7 8
        // 1 1 1 1
        // 2 2 2 2

        // B =
        // 1 0 2 1
        // 0 1 2 0
        // 1 0 1 1
        // 2 1 0 1

        //-----------------------------------
        // STREAM INPUTS DIAGONALLY
        //-----------------------------------

        control = 0; // enable compute

        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk);

            case (i)
                0: begin data_in = {8'd2,8'd1,8'd5,8'd1}; wt_in = {8'd1,8'd0,8'd1,8'd2}; end
                1: begin data_in = {8'd2,8'd1,8'd6,8'd2}; wt_in = {8'd0,8'd1,8'd0,8'd1}; end
                2: begin data_in = {8'd2,8'd1,8'd7,8'd3}; wt_in = {8'd2,8'd2,8'd1,8'd0}; end
                3: begin data_in = {8'd2,8'd1,8'd8,8'd4}; wt_in = {8'd1,8'd0,8'd1,8'd1}; end
                default: begin data_in = 0; wt_in = 0; end
            endcase
        end

        //-----------------------------------
        // Wait for pipeline flush
        //-----------------------------------
        repeat(10) @(posedge clk);

        //-----------------------------------
        // Print result
        //-----------------------------------
        $display("Final Matrix:");
        for (i = 0; i < N*N; i = i + 1)
            $display("C[%0d] = %d", i, acc_out[i*AW +: AW]);

        $finish;
    end

endmodule*/
/*`timescale 1ns / 1ps

module test_MMU;

    parameter N = 4;
    parameter BW = 8;
    parameter AW = 32;

    reg clk;
    reg reset;
    reg control;

    reg [BW*N-1:0] data_in;
    reg [BW*N-1:0] wt_in;

    wire [AW*N*N-1:0] acc_out;

    MMU uut (
        .clk(clk),
        .reset(reset),
        .control(control),
        .data_in(data_in),
        .wt_in(wt_in),
        .acc_out(acc_out)
    );

    //-------------------------------
    // Clock
    //-------------------------------
    always #5 clk = ~clk;

    integer t;

    //-------------------------------
    // Matrices
    //-------------------------------
    // A =
    // 1 2 3 4
    // 5 6 7 8
    // 1 1 1 1
    // 2 2 2 2

    // B =
    // 1 0 2 1
    // 0 1 2 0
    // 1 0 1 1
    // 2 1 0 1

    //-------------------------------
    // Test sequence
    //-------------------------------
    initial begin
        clk = 0;
        reset = 1;
        control = 1;

        data_in = 0;
        wt_in   = 0;

        #20;
        reset = 0;

        //-----------------------------------
        // START COMPUTE
        //-----------------------------------
        control = 0;

        //-----------------------------------
        // STREAM DIAGONALLY
        //-----------------------------------
        for (t = 0; t < 10; t = t + 1) begin
            @(posedge clk);

            //---------------- DATA (A rows) ----------------
            data_in[7:0]   = (t < 4)              ? (t + 1) : 0;     // Row 0: 1 2 3 4
            data_in[15:8]  = (t>=1 && t<5)        ? (t + 4) : 0;     // Row 1: 5 6 7 8
            data_in[23:16] = (t>=2 && t<6)        ? 1       : 0;     // Row 2: 1 1 1 1
            data_in[31:24] = (t>=3 && t<7)        ? 2       : 0;     // Row 3: 2 2 2 2

            //---------------- WEIGHTS (B columns) ----------------
            // Column 0: 1 0 1 2
            wt_in[7:0]   = (t < 4)              ? 
                           ((t==0)?1:(t==2)?1:(t==3)?2:0) : 0;

            // Column 1: 0 1 0 1
            wt_in[15:8]  = (t>=1 && t<5)        ?
                           ((t==2)?1:(t==4)?1:0) : 0;

            // Column 2: 2 2 1 0
            wt_in[23:16] = (t>=2 && t<6)        ?
                           ((t==2)?2:(t==3)?2:(t==4)?1:0) : 0;

            // Column 3: 1 0 1 1
            wt_in[31:24] = (t>=3 && t<7)        ?
                           ((t==3)?1:(t==5)?1:(t==6)?1:0) : 0;

        end

        //-----------------------------------
        // WAIT FOR PIPELINE FLUSH
        //-----------------------------------
        repeat(15) @(posedge clk);

        //-----------------------------------
        // DISPLAY RESULT MATRIX
        //-----------------------------------
        $display("----- FINAL MATRIX C -----");

        for (t = 0; t < N*N; t = t + 1) begin
            $display("C[%0d] = %d", t, acc_out[t*AW +: AW]);
        end

        //-----------------------------------
        // END
        //-----------------------------------
        $finish;
    end

endmodule*/
`timescale 1ns / 1ps

module test_MMU;

    parameter N = 4;
    parameter BW = 8;
    parameter AW = 32;

    reg clk;
    reg reset;
    reg control;

    reg [BW*N-1:0] data_in;
    reg [BW*N-1:0] wt_in;

    wire [AW*N*N-1:0] acc_out;

    MMU uut (
        .clk(clk),
        .reset(reset),
        .control(control),
        .data_in(data_in),
        .wt_in(wt_in),
        .acc_out(acc_out)
    );

    always #5 clk = ~clk;

    integer t, i;

    //-------------------------------
    // USER MATRICES
    //-------------------------------
    reg [7:0] A [0:N-1][0:N-1];
    reg [7:0] B [0:N-1][0:N-1];

    initial begin
        clk = 0;
        reset = 1;
        control = 1;

        data_in = 0;
        wt_in   = 0;

        //-----------------------------------
        // USER FILLS MATRICES HERE
        //-----------------------------------

        // Example:
        A[0][0]=1; A[0][1]=2; A[0][2]=3; A[0][3]=4;
        A[1][0]=5; A[1][1]=6; A[1][2]=7; A[1][3]=8;
        A[2][0]=1; A[2][1]=1; A[2][2]=1; A[2][3]=1;
        A[3][0]=2; A[3][1]=2; A[3][2]=2; A[3][3]=2;

        B[0][0]=1; B[0][1]=0; B[0][2]=2; B[0][3]=1;
        B[1][0]=0; B[1][1]=1; B[1][2]=2; B[1][3]=0;
        B[2][0]=1; B[2][1]=0; B[2][2]=1; B[2][3]=1;
        B[3][0]=2; B[3][1]=1; B[3][2]=0; B[3][3]=1;

        //-----------------------------------
        #20;
        reset = 0;
        control = 0;

        //-----------------------------------
        // SYSTOLIC STREAMING
        //-----------------------------------
        for (t = 0; t < 2*N; t = t + 1) begin
            @(posedge clk);

            data_in = 0;
            wt_in   = 0;

            for (i = 0; i < N; i = i + 1) begin

                // DATA STREAM (rows of A)
                if (t >= i && t < i + N)
                    data_in[i*BW +: BW] = A[i][t - i];

                // WEIGHT STREAM (columns of B)
                if (t >= i && t < i + N)
                    wt_in[i*BW +: BW] = B[t - i][i];
            end
        end

        //-----------------------------------
        // PIPELINE FLUSH
        //-----------------------------------
        repeat(15) @(posedge clk);

        //-----------------------------------
        // DISPLAY RESULT
        //-----------------------------------
        $display("---- RESULT MATRIX ----");
        for (i = 0; i < N*N; i = i + 1)
            $display("C[%0d] = %d", i, acc_out[i*AW +: AW]);

        $finish;
    end

endmodule