module immediate_generator (
    input  [31:0] instruction,
    output reg [31:0] imm_out
);

always @(*) begin
    case (instruction[6:0])

        // I-type (lw + addi)
        7'b0000011,
        7'b0010011: begin
            imm_out = {{20{instruction[31]}}, instruction[31:20]};
        end

        // S-type (sw)
        7'b0100011: begin
            imm_out = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
        end

        default: imm_out = 32'b0;
	// B-type (beq)
	7'b1100011: begin
    		imm_out = {{19{instruction[31]}},
               instruction[31],
               instruction[7],
               instruction[30:25],
               instruction[11:8],
               1'b0};
	end

    endcase
end
endmodule