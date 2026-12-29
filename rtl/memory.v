 // Memory module - 256KB RAM (65536 x 32-bit words)
// mem_addr[17:2] converts byte address to word index (divide by 4 = drop 2 LSBs)
// mem_wstrb controls byte-level writes (bit0=byte0, bit1=byte1, etc.)
// mem_wstrb==0 means read, non-zero means write
 
 
 module memory(
    input clk,
    input rst,

    input        mem_valid,
    input        ram_sel,
    input [31:0] mem_addr,
    input [31:0] mem_wdata,
    input [3:0]  mem_wstrb,
    output reg [31:0] mem_rdata,
    output reg        mem_ready 
 );

    reg [31:0] mem [0:65535] ;

    //write block
    always @(posedge clk) begin
      mem_ready <= 0;
      if (mem_valid & ram_sel) begin
         mem_ready <= 1;
         if (mem_wstrb[0]) mem[mem_addr[17:2]][7:0]   <= mem_wdata[7:0];
         if (mem_wstrb[1]) mem[mem_addr[17:2]][15:8]  <= mem_wdata[15:8];
         if (mem_wstrb[2]) mem[mem_addr[17:2]][23:16] <= mem_wdata[23:16];
         if (mem_wstrb[3]) mem[mem_addr[17:2]][31:24] <= mem_wdata[31:24];

         if (mem_wstrb == 0)
            mem_rdata <= mem[mem_addr[17:2]]; 
      end
    end


 endmodule

