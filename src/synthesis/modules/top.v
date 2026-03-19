module top #(
    parameter DIVISOR = 50000000,
    parameter FILE_NAME = "mem_init.mif",
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
) (
    input clk,
    input [1:0] kbd,
    input [2:0] btn,
    input [9:0] sw,
    output [13:0] mnt,
    output [9:0] led,
    output [27:0] ssd
);
    wire clk_div_out;
    wire rst_n = sw[9];

    wire [ADDR_WIDTH-1:0] addr;
    wire [DATA_WIDTH-1:0] data;
    wire mem_we;
    wire [DATA_WIDTH-1:0] mem;
    wire [ADDR_WIDTH-1:0] pc, sp;
    wire [3:0] ones_pc, tens_pc, ones_sp, tens_sp;

    wire control;
    wire status;
    wire [DATA_WIDTH - 1:0] cpu_in;
    wire [DATA_WIDTH - 1:0] cpu_out;

    wire [15:0] ps2_code;
    wire [23:0] color_code;

    clk_div #(DIVISOR) s_clk (
        .clk(clk),
        .rst_n(rst_n),
        .out(clk_div_out)
    );

    memory #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .FILE_NAME(FILE_NAME)
    ) mem_inst (
        .clk(clk_div_out),
        .we(mem_we),
        .addr(addr),
        .data(data),
        .out(mem)
    );

    cpu #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) cpu_inst (
        .clk(clk_div_out),
        .rst_n(rst_n),
        .in(cpu_in),
        .control(control),
        .status(status),
        .we(mem_we),
        .addr(addr),
        .data(data),
        .mem(mem),
        .pc(pc),
        .sp(sp),
        .out(cpu_out)
    );

    assign led[5] = status;
    assign led[4:0] = cpu_out[4:0];
    
    ps2 ps2 (
        .clk(clk),
        .rst_n(rst_n),
        .ps2_clk(kbd[0]),
        .ps2_data(kbd[1]),
        .code(ps2_code)
    );

    scan_codes sc (
        .clk(clk_div_out),
        .rst_n(rst_n),
        .code(ps2_code),
        .status(status),
        .control(control),
        .num(cpu_in)
    );

    bcd bcd_pc (
        .in(pc), 
        .ones(ones_pc), 
        .tens(tens_pc)
    );
    bcd bcd_sp (
        .in(sp), 
        .ones(ones_sp), 
        .tens(tens_sp)
    );

    ssd ssd0 (
        .in(ones_sp), 
        .out(ssd[6:0])
    );
    ssd ssd1 (
        .in(tens_sp), 
        .out(ssd[13:7])
    );
    ssd ssd2 (
        .in(ones_pc), 
        .out(ssd[20:14])
    );
    ssd ssd3 (
        .in(tens_pc), 
        .out(ssd[27:21])
    );

    color_codes color_codes_cpu_out(
        .num(cpu_out[5:0]), 
        .code(color_code)
    );
    
    vga vga1 (
        .clk(clk),
        .rst_n(rst_n),
        .code(color_code),
        .hsync(mnt[13]),
        .vsync(mnt[12]),
        .red(mnt[11:8]),
        .green(mnt[7:4]),
        .blue(mnt[3:0])
    );

endmodule
