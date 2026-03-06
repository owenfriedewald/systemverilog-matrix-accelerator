`timescale 1ns/1ps

module tb_matrix_mul_accel_rand;
    localparam int N      = 3;
    localparam int DATA_W = 16;
    localparam int ACC_W  = 40;
    localparam int TRIALS = 10;

    logic clk;
    logic rst_n;
    logic start;
    logic busy;
    logic done;

    logic signed [DATA_W-1:0] a_mat [N][N];
    logic signed [DATA_W-1:0] b_mat [N][N];
    logic signed [ACC_W-1:0]  c_mat [N][N];
    integer signed c_ref [N][N];

    int seed;
    int t;
    int i, j, k;
    int errors;
    integer signed ai;
    integer signed bi;
    integer signed tmp;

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

    task automatic build_case;
        for (i = 0; i < N; i++) begin
            for (j = 0; j < N; j++) begin
                a_mat[i][j] = $signed(($random(seed) % 9) - 4);
                b_mat[i][j] = $signed(($random(seed) % 9) - 4);
                c_ref[i][j] = 0;
            end
        end

        for (i = 0; i < N; i++) begin
            for (j = 0; j < N; j++) begin
                tmp = 0;
                for (k = 0; k < N; k++) begin
                    ai = $signed(a_mat[i][k]);
                    bi = $signed(b_mat[k][j]);
                    tmp += (ai * bi);
                end
                c_ref[i][j] = tmp;
            end
        end
    endtask

    task automatic run_case(input int case_idx);
        build_case();

        @(posedge clk);
        start <= 1'b1;
        @(posedge clk);
        start <= 1'b0;

        wait(done);
        @(posedge clk);

        for (i = 0; i < N; i++) begin
            for (j = 0; j < N; j++) begin
                if ($signed(c_mat[i][j]) !== c_ref[i][j]) begin
                    errors++;
                    $error("Mismatch trial=%0d idx=(%0d,%0d): got %0d exp %0d",
                           case_idx, i, j, $signed(c_mat[i][j]), c_ref[i][j]);
                end
            end
        end
    endtask

    initial begin
        clk   = 1'b0;
        rst_n = 1'b0;
        start = 1'b0;
        seed  = 32'h1020_3040;
        errors = 0;

        repeat (3) @(posedge clk);
        rst_n <= 1'b1;

        for (t = 0; t < TRIALS; t++) begin
            run_case(t);
            @(posedge clk);
        end

        if (errors == 0) begin
            $display("RANDOM_PASS trials=%0d", TRIALS);
        end else begin
            $fatal(1, "RANDOM_FAIL errors=%0d", errors);
        end
        #20;
        $finish;
    end
endmodule
