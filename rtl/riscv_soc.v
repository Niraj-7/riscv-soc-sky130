module riscv_soc(
    input clk,
    input rst,

    output uart_tx,
    input uart_rx,
    
    inout [7:0] gpio,
    
    output timer_irq
);
    
    wire mem_valid;
    wire mem_ready;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0]  mem_wstrb;
    wire [31:0] mem_rdata;

    wire ram_sel;
    wire uart_sel;
    wire gpio_sel;
    wire timer_sel;

    wire [31:0] ram_rdata;
    wire [31:0] uart_rdata;
    wire [31:0] gpio_rdata;
    wire [31:0] timer_rdata;

    wire ram_ready;
    wire uart_ready;
    wire gpio_ready;
    wire timer_ready;

    addr_decoder adder_inst(
        .mem_valid (mem_valid),
        .mem_addr  (mem_addr),
        .ram_sel   (ram_sel),
        .uart_sel  (uart_sel),
        .gpio_sel  (gpio_sel),
        .timer_sel (timer_sel)
    );

    gpio #(.WIDTH(8)) gpio_inst(
        .clk        (clk),
        .rst        (rst),
        .mem_valid  (mem_valid),
        .mem_addr   (mem_addr),
        .mem_wdata  (mem_wdata),
        .mem_wstrb  (mem_wstrb),
        .mem_rdata  (gpio_rdata),
        .mem_ready  (gpio_ready),
        .gpio_pins  (gpio)
    );

    memory memory_inst(
        .clk        (clk),
        .rst        (rst),
        .mem_valid  (mem_valid),
        .ram_sel    (ram_sel),
        .mem_addr   (mem_addr),
        .mem_wdata  (mem_wdata),
        .mem_wstrb  (mem_wstrb),
        .mem_rdata  (mem_rdata),
        .mem_ready  (mem_ready)
    );

    uart_tx #(.BAUD_DIV(868)) uart_inst(
        .clk        (clk),
        .rst        (rst),
        .data       (data),
        .start      (start),
        .tx         (uart_tx),
        .busy       (busy)
    );

    timer timer_inst(
        .clk        (clk),
        .rst        (rst),
        .mem_valid  (mem_valid),
        .mem_addr   (mem_addr),
        .mem_wstrb  (mem_wstrb),
        .mem_rdata  (timer_rdata),
        .mem_ready  (timer_ready),
        .irq        (timer_irq)
    );

    picorv32 cpu (
        .clk       (clk),
        .resetn    (~rst),
        .mem_valid (mem_valid),
        .mem_ready (mem_ready),
        .mem_addr  (mem_addr),
        .mem_wdata (mem_wdata),
        .mem_wstrb (mem_wstrb),
        .mem_rdata (mem_rdata)
);

    assign mem_rdata = ram_sel   ? ram_rdata   :
                       uart_sel  ? uart_rdata  :
                       gpio_sel  ? gpio_rdata  :
                       timer_sel ? timer_rdata :
                       32'b0;

    assign mem_ready = ram_sel   ? ram_ready   :
                       uart_sel  ? uart_ready  :
                       gpio_sel  ? gpio_ready  :
                       timer_sel ? timer_ready :
                       1'b0;
endmodule