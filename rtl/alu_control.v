module alu_control (
    input [1:0] alu_op,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] alu_control
);

always @(*) begin
    case (alu_op)

        2'b00: alu_control = 4'b0000; // ADD (lw, sw)

        2'b01: alu_control = 4'b0001; // SUB (beq)

        2'b10: begin // R-type
            case ({funct7, funct3})
                10'b0000000_000: alu_control = 4'b0000; // ADD
                10'b0100000_000: alu_control = 4'b0001; // SUB
                10'b0000000_111: alu_control = 4'b0010; // AND
                10'b0000000_110: alu_control = 4'b0011; // OR
                default: alu_control = 4'b0000;
            endcase
        end

        default: alu_control = 4'b0000;

    endcase
end

endmodule