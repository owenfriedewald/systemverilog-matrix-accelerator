`timescale 1ns/1ps

module tb_matrix_mul_accel;
    localparam int N      = 2;
    localparam int DATA_W = 16;
    localparam int ACC_W  = 40;

    logic clk;
    logic rst_n;
    logic start;
    logic busy;
    logic done;

    logic signed [DATA_W-1:0] a_mat [N][N];
    logic signed [DATA_W-1:0] b_mat [N][N];
    logic signed [ACC_W-1:0]  c_mat [N][N];

    matrix_mul_accel #(
        .N(N),
        .DATA_W(DATA_W),
        .ACC_W(ACC_W)
    ) dut (
        .clk    (clk),
        .rst_n  (rst_n),
        .start  (start),
        .a_mat_i(a_mat),
        .b_mat_i(b_mat),
        .busy   (busy),
        .done   (done),
        .c_mat_o(c_mat)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/tb_matrix_mul_accel.vcd");
        $dumpvars(0, tb_matrix_mul_accel);

        clk   = 1'b0;
        rst_n = 1'b0;
        start = 1'b0;

        a_mat[0][0] = 1; a_mat[0][1] = 2;
        a_mat[1][0] = 3; a_mat[1][1] = 4;

        b_mat[0][0] = 5; b_mat[0][1] = 6;
        b_mat[1][0] = 7; b_mat[1][1] = 8;

        repeat (3) @(posedge clk);
        rst_n <= 1'b1;

        @(posedge clk);
        start <= 1'b1;
        @(posedge clk);
        start <= 1'b0;

        wait(done);
        @(posedge clk);

        $display("C = [[%0d, %0d], [%0d, %0d]]",
                 c_mat[0][0], c_mat[0][1], c_mat[1][0], c_mat[1][1]);

        if ((c_mat[0][0] == 19) && (c_mat[0][1] == 22) &&
            (c_mat[1][0] == 43) && (c_mat[1][1] == 50)) begin
            $display("PASS");
        end else begin
            $error("FAIL");
        end

        #20;
        $finish;
    end
endmodule
