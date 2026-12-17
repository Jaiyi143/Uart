///////////testbench for baud rate generator 
`timescale 1ns/1ps

module tb_baud_gen;
    logic clk   = 0;
    logic rst_n = 0;
    logic tick;

    //50MHZ clock: toggles every 10ns, one cycle = 20ns 
    always #10 clk  = ~clk;
    
    baud_generator #(
            .CLK_FREQ(50_000_000),
            .BAUD_RATE(115_200),
            .OVERSAMPLE(1)
            )
        dut(
            .clk(clk),
            .rst_n(rst_n),
            .tick(tick)
        );

    //count ticks
    int clk_count = 0;

    always @(posedge clk) begin
        if(!rst_n) clk_count = 0;
        else if (tick)begin
            $display("tick at %0d ns, %0d ticks", $time,clk_count);
            clk_count = 1;

        end
        else
        clk_count = clk_count + 1 ;
    end

    //test sequence

    initial begin
            #55 rst_n = 1;
            #50_000; // run 50us(about 5 ticks)
            $stop;  
    end

endmodule