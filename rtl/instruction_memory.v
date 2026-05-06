module instruction_memory (
    input [31:0] addr,
    output [31:0] instruction
);

reg [31:0] memory [0:255];
integer i;

initial begin
    // ✅ Fill ALL with NOP
    for (i = 0; i < 256; i = i + 1)
        memory[i] = 32'h00000013;

    // ✅ Load program (overwrites some)
    $readmemh("programs/program.hex", memory);
end

// ✅ ALWAYS valid
assign instruction = memory[addr[9:2]];

endmodule