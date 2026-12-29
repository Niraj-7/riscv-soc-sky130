module uart_tx #(
    parameter BAUD_DIV = 868
)
(
    input clk,
    input rst,
    input start,
    input [7:0] data,
    output reg tx,
    output reg busy
);

    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    reg [1:0] state;
    reg [9:0] baud_cnt;
    reg [2:0] bit_idx;
    reg [7:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state    <= IDLE;
            tx       <= 1'b1;
            busy     <= 1'b0;
            baud_cnt <= 0;
            bit_idx  <= 0;
        end
        else begin
            case (state)
                IDLE: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;
                    if (start) begin
                        shift_reg <= data;
                        busy      <= 1'b1;
                        baud_cnt  <= 0;
                        state     <= START;
                    end
                end
                START: begin
                    tx <= 1'b0;
                    if (baud_cnt == BAUD_DIV - 1) begin
                        baud_cnt <= 0;
                        bit_idx  <= 0;
                        state    <= DATA;
                    end
                    else begin
                        baud_cnt <= baud_cnt + 1;
                    end
                end
                DATA: begin
                    tx <= shift_reg[bit_idx];
                    if (baud_cnt == BAUD_DIV - 1) begin
                        baud_cnt <= 0;
                        if (bit_idx == 7) begin
                            state <= STOP;
                        end
                        else begin
                            bit_idx <= bit_idx + 1;
                        end
                    end
                    else begin
                        baud_cnt <= baud_cnt + 1;
                    end
                end
                STOP: begin
                    tx <= 1'b1;
                    if (baud_cnt == BAUD_DIV - 1) begin
                        baud_cnt <= 0;
                        state    <= IDLE;
                    end
                    else begin
                        baud_cnt <= baud_cnt + 1;
                    end
                end
            endcase
        end
    end 

endmodule 
