`timescale 1ns/1ps

module matrix_mul_accel #(
    parameter int N      = 4,
    parameter int DATA_W = 16,
    parameter int ACC_W  = 40
) (
    input  logic                                               clk,
    input  logic                                               rst_n,
    input  logic                                               start,
    input  logic signed [DATA_W-1:0]                          a_mat_i [N][N],
    input  logic signed [DATA_W-1:0]                          b_mat_i [N][N],
    output logic                                               busy,
    output logic                                               done,
    output logic signed [ACC_W-1:0]                           c_mat_o [N][N]
);
    typedef enum logic [1:0] {
        S_IDLE,
        S_LOAD,
        S_COMPUTE,
        S_DONE
    } state_t;

    state_t state_q, state_d;

    logic signed [DATA_W-1:0] a_reg [N][N];
    logic signed [DATA_W-1:0] b_reg [N][N];
    logic signed [ACC_W-1:0]  c_acc [N][N];

    logic mac_valid_i;
    logic mac_valid_o [N][N];
    logic signed [ACC_W-1:0] mac_acc_o [N][N];
    logic signed [ACC_W-1:0] acc_feed [N][N];
    logic signed [DATA_W-1:0] a_k [N];
    logic signed [DATA_W-1:0] b_k [N];
    integer i, j;

    int unsigned issue_cnt_q, issue_cnt_d;
    int unsigned retire_cnt_q, retire_cnt_d;
    int unsigned k_sel;

    assign busy = (state_q != S_IDLE) && (state_q != S_DONE);
    assign done = (state_q == S_DONE);

    always_comb begin
        for (i = 0; i < N; i++) begin
            a_k[i] = a_reg[i][k_sel];
            b_k[i] = b_reg[k_sel][i];
        end
    end

    always_comb begin
        for (i = 0; i < N; i++) begin
            for (j = 0; j < N; j++) begin
                if (mac_valid_o[i][j]) begin
                    acc_feed[i][j] = mac_acc_o[i][j];
                end else begin
                    acc_feed[i][j] = c_acc[i][j];
                end
            end
        end
    end

    genvar r, c;
    generate
        for (r = 0; r < N; r++) begin : gen_row
            for (c = 0; c < N; c++) begin : gen_col
                mac_pipe #(
                    .DATA_W(DATA_W),
                    .ACC_W (ACC_W)
                ) u_mac (
                    .clk    (clk),
                    .rst_n  (rst_n),
                    .valid_i(mac_valid_i),
                    .a_i    (a_k[r]),
                    .b_i    (b_k[c]),
                    .acc_i  (acc_feed[r][c]),
                    .valid_o(mac_valid_o[r][c]),
                    .acc_o  (mac_acc_o[r][c])
                );
            end
        end
    endgenerate

    always_comb begin
        state_d      = state_q;
        issue_cnt_d  = issue_cnt_q;
        retire_cnt_d = retire_cnt_q;
        mac_valid_i  = 1'b0;

        if (issue_cnt_q < N) begin
            k_sel = issue_cnt_q;
        end else begin
            k_sel = N - 1;
        end

        case (state_q)
            S_IDLE: begin
                if (start) begin
                    state_d = S_LOAD;
                end
            end

            S_LOAD: begin
                issue_cnt_d  = '0;
                retire_cnt_d = '0;
                state_d      = S_COMPUTE;
            end

            S_COMPUTE: begin
                if (issue_cnt_q < N) begin
                    mac_valid_i = 1'b1;
                    issue_cnt_d = issue_cnt_q + 1;
                end

                if (mac_valid_o[0][0]) begin
                    retire_cnt_d = retire_cnt_q + 1;
                    if (retire_cnt_q + 1 == N) begin
                        state_d = S_DONE;
                    end
                end
            end

            S_DONE: begin
                if (!start) begin
                    state_d = S_IDLE;
                end
            end

            default: state_d = S_IDLE;
        endcase
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q      <= S_IDLE;
            issue_cnt_q  <= '0;
            retire_cnt_q <= '0;

            for (i = 0; i < N; i++) begin
                for (j = 0; j < N; j++) begin
                    a_reg[i][j] <= '0;
                    b_reg[i][j] <= '0;
                    c_acc[i][j] <= '0;
                end
            end
        end else begin
            state_q      <= state_d;
            issue_cnt_q  <= issue_cnt_d;
            retire_cnt_q <= retire_cnt_d;

            if (state_q == S_LOAD) begin
                for (i = 0; i < N; i++) begin
                    for (j = 0; j < N; j++) begin
                        a_reg[i][j] <= a_mat_i[i][j];
                        b_reg[i][j] <= b_mat_i[i][j];
                        c_acc[i][j] <= '0;
                    end
                end
            end else if ((state_q == S_COMPUTE) && mac_valid_o[0][0]) begin
                for (i = 0; i < N; i++) begin
                    for (j = 0; j < N; j++) begin
                        c_acc[i][j] <= mac_acc_o[i][j];
                    end
                end
            end
        end
    end

    always_comb begin
        for (i = 0; i < N; i++) begin
            for (j = 0; j < N; j++) begin
                c_mat_o[i][j] = c_acc[i][j];
            end
        end
    end
endmodule
