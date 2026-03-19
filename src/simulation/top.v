module top;

    reg [2:0] top_oc;
    reg [3:0] top_a, top_b;
    wire [3:0] top_f;

    reg top_clk;
    reg top_rst_n;
    reg top_cl, top_ld, top_inc, top_dec, top_sr, top_sl;
    reg [3:0] top_in;
    reg top_ir, top_il;
    wire [3:0] top_out;

    integer i;

    alu alu1(
        .oc(top_oc),
        .a(top_a),
        .b(top_b),
        .f(top_f)
    );

    register reg1(
        .clk(top_clk),
        .rst_n(top_rst_n),
        .cl(top_cl),
        .ld(top_ld),
        .inc(top_inc),
        .dec(top_dec),
        .sr(top_sr),
        .sl(top_sl),
        .ir(top_ir),
        .il(top_il),
        .in(top_in),
        .out(top_out)
    );

    initial begin
        top_oc = 3'b000;
        top_a = 4'h0;
        top_b = 4'h0;

        for(i = 0; i < 2048; i = i + 1) begin
            {top_oc, top_a, top_b} = i;
            #5;
        end

        $stop;

        #0 top_rst_n = 1'b1;

        top_clk = 1'b0;
        top_rst_n = 1'b0;

        top_cl = 1'b0; 
        top_ld = 1'b0;
        top_inc = 1'b0;
        top_dec = 1'b0;
        top_sr = 1'b0;
        top_sl = 1'b0;
        top_ir = 1'b0;
        top_il = 1'b0;
        top_in = 4'h0;

        #0 top_rst_n = 1'b1;

        repeat(1000) begin
            #5;
            top_cl = $urandom % 2; 
            top_ld = $urandom % 2;
            top_inc = $urandom % 2;
            top_dec = $urandom % 2;
            top_sr = $urandom % 2;
            top_sl = $urandom % 2;
            top_ir = $urandom % 2;
            top_il = $urandom % 2;
            top_in = $urandom_range(15);
        end

        #10 $finish;

    end

    always @(top_oc, top_a, top_b) begin
        $strobe(
            "Time: %2d, oc = %b, a = %b, b = %b, f = %b",
            $time, top_oc, top_a, top_b, top_f
        );
    end

    always @(top_out) begin
        $strobe(
            "Time: %2d, cl = %b, ld = %b, inc = %b, dec = %b, sr = %b, sl = %b, ir = %b, il = %b, in = %b, out = %b",
            $time, top_cl, top_ld, top_inc, top_dec, top_sr, top_sl, top_ir, top_il, top_in, top_out
        );
    end

    always #5 top_clk = ~top_clk;

endmodule
