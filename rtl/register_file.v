module register_file (
    input clk,
    input reg_write,
    input [4:0] rs1, rs2, rd,
    input [31:0] write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);

// 🔴 DECLARE FIRST (important)
reg [31:0] registers [0:31];

integer i;

// 🔴 INITIALIZE

initial begin
    for (i = 0; i < 32; i = i + 1)
        registers[i] = 0;
end

// 🔴 READ (combinational)
assign read_data1 = (rs1 == 0) ? 32'b0 : registers[rs1];
assign read_data2 = (rs2 == 0) ? 32'b0 : registers[rs2];

// 🔴 WRITE (sequential)
always @(posedge clk) begin
    if (reg_write && rd != 0)
        registers[rd] <= write_data;
end

endmodule