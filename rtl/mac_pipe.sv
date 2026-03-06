`timescale 1ns/1ps

module mac_pipe #(
    parameter int DATA_W = 16,
    parameter int ACC_W  = 40
) (
    input  logic                          clk,
    input  logic                          rst_n,
    input  logic                          valid_i,
    input  logic signed [DATA_W-1:0]      a_i,
    input  logic signed [DATA_W-1:0]      b_i,
    input  logic signed [ACC_W-1:0]       acc_i,
    output logic                          valid_o,
    output logic signed [ACC_W-1:0]       acc_o
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o <= 1'b0;
            acc_o   <= '0;
        end else begin
            valid_o <= valid_i;
            acc_o   <= acc_i + ($signed(a_i) * $signed(b_i));
        end
    end
endmodule
