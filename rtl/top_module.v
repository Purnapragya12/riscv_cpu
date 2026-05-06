module top_module(input clk, input reset);

// ================= PC =================
wire [31:0] pc_current, pc_next;
wire stall;

pc pc_inst (
    .clk(clk),
    .reset(reset),
    .next_pc(pc_next),
    .pc_out(pc_current)
);

assign pc_next = stall ? pc_current : pc_current + 4;


// ================= IMEM =================
wire [31:0] instruction;

instruction_memory imem (
    .addr(pc_current),
    .instruction(instruction)
);


// ================= IF/ID =================
reg [31:0] if_id_instruction;
reg [31:0] if_id_pc;

always @(posedge clk) begin
    if (reset) begin
        if_id_instruction <= 32'h00000013;
        if_id_pc <= 0;
    end
    else if (!stall) begin
        if_id_instruction <= instruction;
        if_id_pc <= pc_current;
    end
end

wire [31:0] instruction_d = if_id_instruction;


// ================= DECODE =================
wire [6:0] opcode = instruction_d[6:0];
wire [4:0] rd     = instruction_d[11:7];
wire [2:0] funct3 = instruction_d[14:12];
wire [4:0] rs1    = instruction_d[19:15];
wire [4:0] rs2    = instruction_d[24:20];
wire [6:0] funct7 = instruction_d[31:25];


// ================= CONTROL =================
wire reg_write, mem_read, mem_write, alu_src;
wire [1:0] alu_op;

control_unit ctrl (
    .opcode(opcode),
    .reg_write(reg_write),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .alu_src(alu_src),
    .branch(),
    .alu_op(alu_op)
);


// ================= REGISTER FILE =================
wire [31:0] read_data1, read_data2;
wire [31:0] write_back;

register_file rf (
    .clk(clk),
    .reg_write(mem_wb_reg_write),
    .rs1(rs1),
    .rs2(rs2),
    .rd(mem_wb_rd),
    .write_data(write_back),
    .read_data1(read_data1),
    .read_data2(read_data2)
);


// ================= IMM =================
wire [31:0] imm_out;

immediate_generator imm_gen (
    .instruction(instruction_d),
    .imm_out(imm_out)
);


// ================= ID/EX =================
reg [31:0] id_ex_read_data1, id_ex_read_data2, id_ex_imm;
reg [4:0] id_ex_rd, id_ex_rs1, id_ex_rs2;
reg [2:0] id_ex_funct3;
reg [6:0] id_ex_funct7;

reg id_ex_reg_write, id_ex_mem_read, id_ex_mem_write, id_ex_alu_src;
reg [1:0] id_ex_alu_op;

always @(posedge clk) begin
    if (reset) begin
        id_ex_read_data1 <= 0;
        id_ex_read_data2 <= 0;
        id_ex_imm <= 0;
        id_ex_rd <= 0;
        id_ex_rs1 <= 0;
        id_ex_rs2 <= 0;
        id_ex_funct3 <= 0;
        id_ex_funct7 <= 0;
        id_ex_reg_write <= 0;
        id_ex_mem_read <= 0;
        id_ex_mem_write <= 0;
        id_ex_alu_src <= 0;
        id_ex_alu_op <= 0;
    end
    else if (stall) begin
        // bubble
        id_ex_reg_write <= 0;
        id_ex_mem_read <= 0;
        id_ex_mem_write <= 0;
    end
    else begin
        id_ex_read_data1 <= read_data1;
        id_ex_read_data2 <= read_data2;
        id_ex_imm <= imm_out;
        id_ex_rd <= rd;
        id_ex_rs1 <= rs1;
        id_ex_rs2 <= rs2;
        id_ex_funct3 <= funct3;
        id_ex_funct7 <= funct7;
        id_ex_reg_write <= reg_write;
        id_ex_mem_read <= mem_read;
        id_ex_mem_write <= mem_write;
        id_ex_alu_src <= alu_src;
        id_ex_alu_op <= alu_op;
    end
end


// ================= STALL UNIT =================
wire [4:0] if_id_rs1 = if_id_instruction[19:15];
wire [4:0] if_id_rs2 = if_id_instruction[24:20];

stall_unit stall_u (
    .id_ex_rd(id_ex_rd),
    .id_ex_mem_read(id_ex_mem_read),
    .if_id_rs1(if_id_rs1),
    .if_id_rs2(if_id_rs2),
    .stall(stall)
);


// ================= ALU CONTROL =================
wire [3:0] alu_control_signal;

alu_control alu_ctrl (
    .alu_op(id_ex_alu_op),
    .funct3(id_ex_funct3),
    .funct7(id_ex_funct7),
    .alu_control(alu_control_signal)
);


// ================= FORWARDING =================
wire [1:0] forward_a, forward_b;

forwarding_unit fwd (
    .id_ex_rs1(id_ex_rs1),
    .id_ex_rs2(id_ex_rs2),
    .ex_mem_rd(ex_mem_rd),
    .ex_mem_reg_write(ex_mem_reg_write),
    .mem_wb_rd(mem_wb_rd),
    .mem_wb_reg_write(mem_wb_reg_write),
    .forward_a(forward_a),
    .forward_b(forward_b)
);


// ================= ALU INPUT =================
wire [31:0] alu_src_a, alu_src_b, forwarded_b;

assign alu_src_a =
    (forward_a == 2'b10) ? ex_mem_alu_result :
    (forward_a == 2'b01) ? write_back :
    id_ex_read_data1;

assign forwarded_b =
    (forward_b == 2'b10) ? ex_mem_alu_result :
    (forward_b == 2'b01) ? write_back :
    id_ex_read_data2;

assign alu_src_b =
    (id_ex_alu_src) ? id_ex_imm : forwarded_b;


// ================= ALU =================
wire [31:0] alu_result;
wire zero;

alu alu_inst (
    .a(alu_src_a),
    .b(alu_src_b),
    .alu_control(alu_control_signal),
    .result(alu_result),
    .zero(zero)
);


// ================= EX/MEM =================
reg [31:0] ex_mem_alu_result, ex_mem_write_data;
reg [4:0] ex_mem_rd;
reg ex_mem_reg_write, ex_mem_mem_read, ex_mem_mem_write;

always @(posedge clk) begin
    if (reset) begin
        ex_mem_alu_result <= 0;
        ex_mem_write_data <= 0;
        ex_mem_rd <= 0;
        ex_mem_reg_write <= 0;
        ex_mem_mem_read <= 0;
        ex_mem_mem_write <= 0;
    end
    else begin
        ex_mem_alu_result <= alu_result;
        ex_mem_write_data <= forwarded_b;
        ex_mem_rd <= id_ex_rd;
        ex_mem_reg_write <= id_ex_reg_write;
        ex_mem_mem_read <= id_ex_mem_read;
        ex_mem_mem_write <= id_ex_mem_write;
    end
end


// ================= DMEM =================
wire [31:0] mem_read_data;

data_memory dmem (
    .clk(clk),
    .addr(ex_mem_alu_result),
    .write_data(ex_mem_write_data),
    .mem_read(ex_mem_mem_read),
    .mem_write(ex_mem_mem_write),
    .read_data(mem_read_data)
);


// ================= MEM/WB =================
reg [31:0] mem_wb_read_data, mem_wb_alu_result;
reg [4:0] mem_wb_rd;
reg mem_wb_reg_write, mem_wb_mem_read;

always @(posedge clk) begin
    if (reset) begin
        mem_wb_read_data <= 0;
        mem_wb_alu_result <= 0;
        mem_wb_rd <= 0;
        mem_wb_reg_write <= 0;
        mem_wb_mem_read <= 0;
    end
    else begin
        mem_wb_read_data <= (ex_mem_mem_read) ? mem_read_data : 0;
        mem_wb_alu_result <= ex_mem_alu_result;
        mem_wb_rd <= ex_mem_rd;
        mem_wb_reg_write <= ex_mem_reg_write;
        mem_wb_mem_read <= ex_mem_mem_read;
    end
end


// ================= WRITE BACK =================
assign write_back =
    (mem_wb_mem_read) ? mem_wb_read_data : mem_wb_alu_result;

endmodule