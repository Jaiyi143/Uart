///////////testbench for uart transmitter
`timescale 1ns/1ps

module tb_uart_tx;
    localparam int BIT_TIME = 8680; //1 BIT AT 115200 BAUD IN NS
    logic       clk     = 0;
    logic       rst_n   = 0;
    logic [7:0] tx_data = 8'h00; //8 but parallel input
    logic       tx_start= 0;
    logic       tx_line; //asynchronus serail out 
    logic       tx_busy;

    logic [7:0] rx_byte;
    logic [7:0] data_list [5] = '{8'h55, 8'hAA, 8'h33, 8'hCC, 8'h00};
    //50MHZ clock: toggles every 10ns, one cycle = 20ns
    always #10 clk = ~clk;

    uart_tx #(
            .CLK_FREQ(50_000_000),
            .BAUD_RATE(115_200)
            )
        dut(
            .clk(clk),
            .rst_n(rst_n),
            .tx_data(tx_data),
            .tx_start(tx_start),
            .tx_line(tx_line),
            .tx_busy(tx_busy)
        );


    //test sequence: two back-to-back bytes
    initial begin
        #50 rst_n = 1;
        for(int i = 0; i <5; i++)begin
            @(negedge clk);
            tx_data = data_list[i];
            tx_start = 1;
            @(negedge clk);
            tx_start = 0;

            @(negedge tx_line);
            #(BIT_TIME / 2);
            for (int b = 0; b < 8; b++) begin
                #(BIT_TIME);
                rx_byte[b] = tx_line;
            end

            $display("Byte %0d: tx_data = 0x%h, tx_line = 0x%h", i + 1 , data_list[i], rx_byte);

            wait (!tx_busy);
        end
        #(BIT_TIME);
        $stop;
    end

endmodule
