module gpio #(
    parameter WIDTH = 8
)(
    input clk,
    input rst,

    input        mem_valid,
    input [31:0] mem_addr,
    input [31:0] mem_wdata,
    input [3:0]  mem_wstrb,
    output reg [31:0] mem_rdata,
    output reg        mem_ready,

    //actual gpio pins
    inout [WIDTH-1:0] gpio_pins
);

    reg [WIDTH-1:0] direction_reg;
    reg [WIDTH-1:0] output_reg;
    reg [WIDTH-1:0] input_reg;

    //tristatelogic - drive or float each pin
    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin
            assign gpio_pins[i] = direction_reg[i] ? output_reg[i] : 1'bz;
        end
    endgenerate
    
    always @(posedge clk) begin
        input_reg <= gpio_pins;
    end

    //read logic - sample input pins every clock
    //bus inteface - handle reads and writes to three registers
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            direction_reg <= 0;
            output_reg <= 0;
        end
        else begin
            mem_ready <= 0;
            if (mem_valid) begin
                mem_ready <= 1;

                if (mem_wstrb != 0) begin
                    if (mem_addr[3:0] == 4'h0) begin
                        direction_reg <= mem_wdata[WIDTH-1:0];
                    end
                    else if (mem_addr[3:0] == 4'h4) begin
                        output_reg <= mem_wdata[WIDTH-1:0];
                    end
                end
                else begin
                    if (mem_addr[3:0] == 4'h0) begin
                        mem_rdata <= {{(32-WIDTH){1'b0}}, direction_reg};
                    end
                    else if (mem_addr[3:0] == 4'h4) begin
                        mem_rdata <= {{(32-WIDTH){1'b0}}, output_reg};
                    end
                    else if (mem_addr[3:0] == 4'h8) begin
                        mem_rdata <= {{(32-WIDTH){1'b0}}, input_reg};
                    end

                end
            end   
        end
    end

endmodule
