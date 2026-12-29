module timer(
    input clk,
    input rst,

    //memory bus interface
    input        mem_valid,
    input [31:0] mem_addr,
    input [31:0] mem_wdata,
    input [3:0]  mem_wstrb,
    output reg [31:0] mem_rdata,
    output reg        mem_ready,

    output reg irq
);

    reg [31:0] load_reg;   //value to count from
    reg [31:0] count_reg;  //current count value
    reg [1:0]  control_reg;  //bit0 = enable, bit1 = irq enable
    reg        status_reg; //bit0 = done flag

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            load_reg    <= 0;
            control_reg <= 0;
            status_reg  <= 0;
            count_reg   <= 0;
            irq         <= 0;
        end
        else begin
            if (control_reg[0] == 1) begin
                if (count_reg == 0) begin
                    count_reg <= load_reg;
                    status_reg <= 1;
                    if (control_reg[1] == 1) begin
                        irq <= 1;
                    end
                end
                else begin
                    count_reg <= count_reg - 1;
                    irq <= 0;
                end
            end

            mem_ready <= 0;
            if (mem_valid) begin
                mem_ready <= 1;

                if (mem_wstrb != 0) begin
                    if (mem_addr[3:0] == 4'h0) begin
                        load_reg <= mem_wdata;
                    end
                    else if (mem_addr[3:0] == 4'h4) begin
                        control_reg <= mem_wdata[1:0];
                    end
                end
                else begin
                    if (mem_addr[3:0] == 4'h0) begin
                        mem_rdata <= load_reg;
                    end
                    else if (mem_addr[3:0] == 4'h4) begin
                        mem_rdata <= control_reg;
                    end
                    else if (mem_addr[3:0] == 4'h8) begin
                        mem_rdata <= {31'b0, status_reg};
                        status_reg <= 0;
                    end
                end
            end
        end
    end
    
endmodule