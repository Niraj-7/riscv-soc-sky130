module addr_decoder(
    input        mem_valid,
    input [31:0] mem_addr,

    output reg ram_sel,
    output reg uart_sel,
    output reg gpio_sel,
    output reg timer_sel
);
    parameter RAM   = 32'h00000000;
    parameter UART  = 32'h10000000;
    parameter GPIO  = 32'h10001000;
    parameter TIMER = 32'h10002000;

    always @(*) begin
        ram_sel   = 0;
        uart_sel  = 0;
        gpio_sel  = 0;
        timer_sel = 0;

        if (mem_valid) begin
            if (mem_addr[31:16] == 16'h0000) begin
                ram_sel = 1;
            end
            else if (mem_addr == UART) begin
                uart_sel = 1;
            end
            else if (mem_addr == GPIO) begin
                gpio_sel = 1;
            end
            else if (mem_addr == TIMER) begin
                timer_sel = 1;
            end
        end
    end

endmodule