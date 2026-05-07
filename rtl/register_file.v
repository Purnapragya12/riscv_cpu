module register_file(
    input clk,
    input reset,
    input reg_write,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);

    reg [31:0] registers [0:31];

    integer i;

    // 🔥 Reset all registers → no X
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;
        end
        else begin
            // 🔥 Write only if rd != 0
            if (reg_write && rd != 0)
                registers[rd] <= write_data;
        end
    end

    // 🔥 Combinational reads (always stable)
    assign read_data1 = (rs1 == 0) ? 32'b0 : registers[rs1];
    assign read_data2 = (rs2 == 0) ? 32'b0 : registers[rs2];

endmodule