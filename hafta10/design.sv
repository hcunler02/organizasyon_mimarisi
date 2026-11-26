
module register_8bit (
    input  logic       clk,  
    input  logic       rst,   
    input  logic       en,   
    input  logic [7:0] d,     
    output logic [7:0] q     
);
    always_ff @(posedge clk or posedge rst) begin
        if (rst)     q <= 8'd0;
        else if (en) q <= d;
    end
endmodule

module program_counter (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    input  logic       jump_en,
    input  logic [7:0] jump_addr,
    output logic [7:0] pc
);
    logic [7:0] pc_next;

   
    assign pc_next = jump_en ? jump_addr : (pc + 8'd1);

    register_8bit u_pc_reg (
        .clk (clk),
        .rst (rst),
        .en  (en),
        .d   (pc_next),
        .q   (pc)
    );
endmodule
