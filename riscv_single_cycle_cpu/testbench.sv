module testbench;
    logic clk;
    logic rst;
    int   errors;

    riscv_single_cycle dut (.clk(clk), .rst(rst));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check(input string name, input logic [31:0] actual, input logic [31:0] expected);
        if (actual !== expected) begin
            errors++;
            $display("HATA  %s = %0d (beklenen %0d)", name, actual, expected);
        end else begin
            $display("DOGRU %s = %0d", name, actual);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);

        errors = 0;
        rst = 1'b1;
        @(negedge clk);
        rst = 1'b0;

        repeat (8) begin
            #1;
            $display("PC=%2d instr=%h alu=%0d zero=%b pc_src=%b",
                     dut.pc, dut.instr, dut.alu_result, dut.zero, dut.pc_src);
            @(negedge clk);
        end

        check("x1", dut.u_regfile.regs[1], 32'd10);
        check("x2", dut.u_regfile.regs[2], 32'd6);
        check("x3", dut.u_regfile.regs[3], 32'd16);
        check("x4", dut.u_regfile.regs[4], 32'd4);
        check("x5", dut.u_regfile.regs[5], 32'd16);
        check("x6", dut.u_regfile.regs[6], 32'd0);
        check("x7", dut.u_regfile.regs[7], 32'd20);
        check("RAM[4]", dut.u_dmem.ram[1], 32'd16);

        if (errors == 0) $display("TUM TESTLER GECTI");
        else             $display("%0d TEST BASARISIZ", errors);
        $finish;
    end
endmodule
