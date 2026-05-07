module top_module(
    input clk,
    input reset
);

// ================= PC =================
reg [31:0] pc;
wire [31:0] pc_next;

wire predict_taken;
wire [31:0] predicted_target;

assign pc_next = (mispredict) ? ex_mem_branch_target :
                 (predict_taken) ? predicted_target :
                 pc + 4;

always @(posedge clk or posedge reset) begin
    if (reset)
        pc <= 0;
    else if (!stall)
        pc <= pc_next;
end


// ================= INSTRUCTION MEMORY =================
wire [31:0] instruction;

instruction_memory imem(
    .addr(pc),
    .instruction(instruction)
);


// ================= BRANCH PREDICTOR =================
branch_predictor bp(
    .clk(clk),
    .reset(reset),
    .pc(pc),
    .predict_taken(predict_taken),
    .predicted_target(predicted_target),
    .update(ex_mem_branch),
    .actual_taken(ex_mem_branch_taken),
    .actual_target(ex_mem_branch_target)
);


// ================= IF/ID =================
reg [31:0] if_id_pc, if_id_instruction;

always @(posedge clk or posedge reset) begin
    if (reset || mispredict) begin
        if_id_pc <= 0;
        if_id_instruction <= 0;
    end else if (!stall) begin
        if_id_pc <= pc;
        if_id_instruction <= instruction;
    end
end

wire [4:0] if_id_rs1 = if_id_instruction[19:15];
wire [4:0] if_id_rs2 = if_id_instruction[24:20];


// ================= REGISTER FILE =================
wire [31:0] read_data1, read_data2;

register_file rf(
    .clk(clk),
    .reg_write(mem_wb_reg_write),
    .rs1(if_id_rs1),
    .rs2(if_id_rs2),
    .rd(mem_wb_rd),
    .write_data(write_back),
    .read_data1(read_data1),
    .read_data2(read_data2)
);


// ================= CONTROL =================
wire mem_read, mem_write, alu_src, reg_write, branch;
wire [1:0] alu_op;

control_unit ctrl(
    .opcode(if_id_instruction[6:0]),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .alu_src(alu_src),
    .reg_write(reg_write),
    .branch(branch),
    .alu_op(alu_op)
);


// ================= IMMEDIATE =================
wire [31:0] imm_out;

immediate_generator imm(
    .instruction(if_id_instruction),
    .imm_out(imm_out)
);


// ================= STALL UNIT =================
wire stall;

stall_unit stall_u(
    .id_ex_mem_read(id_ex_mem_read),
    .id_ex_rd(id_ex_rd),
    .if_id_rs1(if_id_rs1),
    .if_id_rs2(if_id_rs2),
    .stall(stall)
);


// ================= ID/EX =================
reg [31:0] id_ex_pc, id_ex_read_data1, id_ex_read_data2, id_ex_imm;
reg [4:0] id_ex_rs1, id_ex_rs2, id_ex_rd;
reg id_ex_mem_read, id_ex_mem_write, id_ex_reg_write, id_ex_alu_src, id_ex_branch;
reg [1:0] id_ex_alu_op;

always @(posedge clk or posedge reset) begin
    if (reset || mispredict) begin
        id_ex_pc <= 0;
        id_ex_read_data1 <= 0;
        id_ex_read_data2 <= 0;
        id_ex_imm <= 0;
        id_ex_rs1 <= 0;
        id_ex_rs2 <= 0;
        id_ex_rd <= 0;
        id_ex_mem_read <= 0;
        id_ex_mem_write <= 0;
        id_ex_reg_write <= 0;
        id_ex_alu_src <= 0;
        id_ex_branch <= 0;
        id_ex_alu_op <= 0;
    end else if (!stall) begin
        id_ex_pc <= if_id_pc;
        id_ex_read_data1 <= read_data1;
        id_ex_read_data2 <= read_data2;
        id_ex_imm <= imm_out;
        id_ex_rs1 <= if_id_rs1;
        id_ex_rs2 <= if_id_rs2;
        id_ex_rd <= if_id_instruction[11:7];
        id_ex_mem_read <= mem_read;
        id_ex_mem_write <= mem_write;
        id_ex_reg_write <= reg_write;
        id_ex_alu_src <= alu_src;
        id_ex_branch <= branch;
        id_ex_alu_op <= alu_op;
    end
end


// ================= FORWARDING =================
wire [1:0] forward_a, forward_b;

forwarding_unit fwd(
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
wire [31:0] alu_a, alu_b, forwarded_b;

assign alu_a = (forward_a == 2'b10) ? ex_mem_alu_result :
               (forward_a == 2'b01) ? write_back :
               id_ex_read_data1;

assign forwarded_b = (forward_b == 2'b10) ? ex_mem_alu_result :
                     (forward_b == 2'b01) ? write_back :
                     id_ex_read_data2;

assign alu_b = id_ex_alu_src ? id_ex_imm : forwarded_b;


// ================= ALU =================
wire [31:0] alu_result;
wire zero;

alu alu_inst(
    .a(alu_a),
    .b(alu_b),
    .alu_control(4'b0010),
    .result(alu_result),
    .zero(zero)
);


// ================= BRANCH EXECUTION =================
wire [31:0] branch_target;
assign branch_target = id_ex_pc + id_ex_imm;

wire branch_taken_actual = id_ex_branch & zero;
wire mispredict = (predict_taken != branch_taken_actual);


// ================= EX/MEM =================
reg [31:0] ex_mem_alu_result, ex_mem_write_data, ex_mem_branch_target;
reg [4:0] ex_mem_rd;
reg ex_mem_mem_read, ex_mem_mem_write, ex_mem_reg_write;
reg ex_mem_branch, ex_mem_branch_taken;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        ex_mem_alu_result <= 0;
        ex_mem_write_data <= 0;
        ex_mem_branch_target <= 0;
        ex_mem_rd <= 0;
        ex_mem_mem_read <= 0;
        ex_mem_mem_write <= 0;
        ex_mem_reg_write <= 0;
        ex_mem_branch <= 0;
        ex_mem_branch_taken <= 0;
    end else begin
        ex_mem_alu_result <= alu_result;
        ex_mem_write_data <= forwarded_b;
        ex_mem_branch_target <= branch_target;
        ex_mem_rd <= id_ex_rd;
        ex_mem_mem_read <= id_ex_mem_read;
        ex_mem_mem_write <= id_ex_mem_write;
        ex_mem_reg_write <= id_ex_reg_write;
        ex_mem_branch <= id_ex_branch;
        ex_mem_branch_taken <= branch_taken_actual;
    end
end


// ================= DATA MEMORY =================
wire [31:0] mem_read_data;

data_memory dmem(
    .clk(clk),
    .mem_read(ex_mem_mem_read),
    .mem_write(ex_mem_mem_write),
    .addr(ex_mem_alu_result),
    .write_data(ex_mem_write_data),
    .read_data(mem_read_data)
);


// ================= MEM/WB =================
reg [31:0] mem_wb_data;
reg [4:0] mem_wb_rd;
reg mem_wb_reg_write;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        mem_wb_data <= 0;
        mem_wb_rd <= 0;
        mem_wb_reg_write <= 0;
    end else begin
        mem_wb_data <= ex_mem_mem_read ? mem_read_data : ex_mem_alu_result;
        mem_wb_rd <= ex_mem_rd;
        mem_wb_reg_write <= ex_mem_reg_write;
    end
end


// ================= WRITE BACK =================
wire [31:0] write_back;
assign write_back = mem_wb_data;

endmodule