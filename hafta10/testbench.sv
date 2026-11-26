module testbench;
    logic       clk;
    logic       rst, en, jump_en;
    logic [7:0] jump_addr;
    logic [7:0] pc;
    int         errors = 0;

    program_counter dut (
        .clk(clk), .rst(rst), .en(en),
        .jump_en(jump_en), .jump_addr(jump_addr), .pc(pc)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic check(input string olay, input logic [7:0] beklenen);
        if (pc === beklenen) $display("[%0t ns] %-28s pc=%0d (beklenen %0d)  OK",   $time, olay, pc, beklenen);
        else begin
            $display("[%0t ns] %-28s pc=%0d (beklenen %0d)  HATA", $time, olay, pc, beklenen);
            errors++;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);

        rst = 1; en = 0; jump_en = 0; jump_addr = 8'd0;
        #2  check("Asenkron Reset", 8'd0);

        #10 rst = 0; en = 1;
        #4  check("1. vurus (PC+1)", 8'd1);   
        #10 check("2. vurus (PC+1)", 8'd2);   
        #10 check("3. vurus (PC+1)", 8'd3);   

        en = 0;
        #10 check("4. vurus (duraklatma)", 8'd3);  
        #10 check("5. vurus (duraklatma)", 8'd3);  

        en = 1; jump_en = 1; jump_addr = 8'd20;
        #10 check("6. vurus (atlama->20)", 8'd20); 

        jump_en = 0;
        #10 check("7. vurus (21)", 8'd21);        
        #10 check("8. vurus (22)", 8'd22);        

        #4;
        if (errors == 0) $display("TUM TESTLER BASARILI");
        else             $display("%0d HATA BULUNDU", errors);
        $finish;
    end
endmodule
