module alu_control(
    input [1:0] alu_op,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] alu_control
);

always @(*) begin
    case (alu_op)
        2'b00: alu_control = 4'b0010; // ADD
        2'b01: alu_control = 4'b0110; // SUB
        2'b10: begin
            case ({funct7, funct3})
                10'b0000000000: alu_control = 4'b0010; // ADD
                10'b0100000000: alu_control = 4'b0110; // SUB
                default: alu_control = 4'b0010;
            endcase
        end
        default: alu_control = 4'b0010;
    endcase
end

endmodule