module control_unit(
    input [6:0] opcode,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg alu_src,
    output reg branch,
    output reg [1:0] alu_op
);

always @(*) begin
    reg_write = 0;
    mem_read  = 0;
    mem_write = 0;
    alu_src   = 0;
    branch    = 0;
    alu_op    = 2'b00;

    case(opcode)
        7'b0110011: begin // R-type
            reg_write = 1;
            alu_op = 2'b10;
        end

        7'b0010011: begin // I-type
            reg_write = 1;
            alu_src = 1;
            alu_op = 2'b10;
        end

        7'b0000011: begin // LOAD
            reg_write = 1;
            mem_read = 1;
            alu_src = 1;
            alu_op = 2'b00;
        end

        7'b0100011: begin // STORE
            mem_write = 1;
            alu_src = 1;
            alu_op = 2'b00;
        end

        7'b1100011: begin // BRANCH
            branch = 1;
            alu_op = 2'b01;
        end
    endcase
end

endmodule