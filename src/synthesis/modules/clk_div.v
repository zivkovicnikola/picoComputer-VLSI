module clk_div #(
    parameter DIVISOR = 50_000_000
)(
    input clk,
    input rst_n,
    output reg out
);
    reg out_next;
    integer timer_reg, timer_next;
    
    always @(posedge clk, negedge rst_n)
        if (!rst_n) begin
            out <= 1'b0;
            timer_reg <= 0;
        end else begin
            out <= out_next;
            timer_reg <= timer_next;
        end
    
    always @(*) begin
        out_next = out;
        timer_next = timer_reg;
        if (timer_reg == (DIVISOR / 2 - 1)) begin
            out_next = ~out;
            timer_next = 0;
        end else begin
            timer_next = timer_reg + 1;
        end
    end

endmodule