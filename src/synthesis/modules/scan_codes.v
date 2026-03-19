module scan_codes (
    input clk,
    input rst_n,
    input [15:0] code,
    input status,
    output reg control,
    output reg [3:0] num
);

    localparam scancode_0 = 8'h45;
    localparam scancode_1 = 8'h16;
    localparam scancode_2 = 8'h1E;
    localparam scancode_3 = 8'h26;
    localparam scancode_4 = 8'h25;
    localparam scancode_5 = 8'h2E;
    localparam scancode_6 = 8'h36;
    localparam scancode_7 = 8'h3D;
    localparam scancode_8 = 8'h3E;
    localparam scancode_9 = 8'h46;

    localparam scancode_break = 8'hF0;

    reg [3:0] num_prev;
    wire key_released = code[15:8] == scancode_break;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            control <= 1'b0;
            num <= 4'b0;
            num_prev <= 4'b0;
        end else begin
            if(status == 1'b1) begin 

                case (code[7:0]) 

                scancode_0: begin
                    num <= 0;
                end
                scancode_1: begin
                    num <= 1;
                end
                scancode_2: begin
                    num <= 2;
                end
                scancode_3: begin
                    num <= 3;
                end
                scancode_4: begin
                    num <= 4;
                end
                scancode_5: begin
                    num <= 5;
                end
                scancode_6: begin
                    num <= 6;
                end
                scancode_7: begin
                    num <= 7;
                end
                scancode_8: begin
                    num <= 8;
                end
                scancode_9: begin
                    num <= 9;
                end
                default: ;
                
                endcase

                if (key_released && num != num_prev) begin
                    control <= 1'b1;
                end
            end else begin 
                control <= 1'b0;
                num_prev <= num;
            end
        end
    end

endmodule