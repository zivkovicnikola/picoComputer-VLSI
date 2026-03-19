module vga (
    input clk,
    input rst_n,
    input [23:0] code,
    output wire hsync,
    output wire vsync,
    output wire [3:0] red,
    output wire [3:0] green,
    output wire [3:0] blue
);

    localparam x_vis = 800;
    localparam x_frontporch = 56;
    localparam x_syncpulse = 120;
    localparam x_backporch = 64;

    localparam x_syncstart = x_vis + x_frontporch;
    localparam x_syncend = x_syncstart + x_syncpulse;
    localparam x_lineend = x_syncend + x_backporch;

    
    localparam y_vis = 600;
    localparam y_frontporch = 37;
    localparam y_syncpulse = 6;
    localparam y_backporch = 23;

    localparam y_syncstart = y_vis + y_frontporch;
    localparam y_syncend = y_syncstart + y_syncpulse;
    localparam y_lineend = y_syncend + y_backporch;

    reg [10:0] x_reg, x_next;
    reg [9:0] y_reg, y_next;

    assign {red, green, blue} = (x_reg < x_vis && y_reg < y_vis) ?
    (x_reg < (x_vis/2) ? code[23:12] : code[11:0]) : 0;

    assign hsync = x_reg >= x_syncstart && x_reg < x_syncend;
    assign vsync = y_reg >= y_syncstart && y_reg < y_syncend;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            x_reg <= 0;
            y_reg <= 0;
        end
        else begin
            x_reg <= x_next;
            y_reg <= y_next;
        end
    end

    always @(*) begin
        if (x_reg == x_lineend - 1) begin
            x_next = 0;
            if (y_reg == y_lineend - 1)
                y_next = 0;
            else
                y_next = y_reg + 1;
        end else begin
            x_next = x_reg + 1; 
            y_next = y_reg;
        end
    end
    
endmodule