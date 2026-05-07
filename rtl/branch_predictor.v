module branch_predictor(
    input clk,
    input reset,
    input [31:0] pc,
    output reg predict_taken,
    input update,
    input actual_taken,
    input [31:0] update_pc
);

reg state;

always @(posedge clk) begin
    if (reset)
        state <= 0;
    else if (update)
        state <= actual_taken;
end

always @(*) begin
    predict_taken = state;
end

endmodule