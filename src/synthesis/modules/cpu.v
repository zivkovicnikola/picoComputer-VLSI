module cpu #(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
) (
    input clk,
    input rst_n,
    input [DATA_WIDTH-1:0] mem,
    input [DATA_WIDTH-1:0] in,
    input control,
    output status,
    output reg we,
    output [ADDR_WIDTH-1:0] addr,
    output [DATA_WIDTH-1:0] data,
    output [DATA_WIDTH-1:0] out,
    output [ADDR_WIDTH-1:0] pc,
    output [ADDR_WIDTH-1:0] sp
);

    localparam reset = 6'd0;
    localparam fetch1 = 6'd1;
    localparam wait_mem1 = 6'd2;
    localparam load_mdr = 6'd3; 
    localparam load_ir = 6'd4;
    localparam decode1 = 6'd5; 
    localparam wait_mem2 = 6'd6; 
    localparam load_addrOp1 = 6'd7;
    localparam ind_adr1 = 6'd8;
    localparam wait_mem3 = 6'd9;
    localparam decode2 = 6'd10;
    localparam wait_mem4 = 6'd11;
    localparam ind_adr2 = 6'd12;
    localparam wait_mem5 = 6'd13;
    localparam load_addrOp2 = 6'd14;
    localparam decode3 = 6'd15;
    localparam wait_mem6 = 6'd16;
    localparam ind_adr3 = 6'd17;
    localparam wait_mem7 = 6'd18;
    localparam load_addrOp3 = 6'd19;
    localparam execute = 6'd20;
    localparam mov_op = 6'd21;
    localparam mov_op_execute1 = 6'd22;
    localparam mov_op_execute2 = 6'd23;
    localparam add_op = 6'd24;
    localparam add_op_execute1 = 6'd25;
    localparam alu_execute1 = 6'd26;
    localparam mem_write_alu1 = 6'd27;
    localparam in_op_execute1 = 6'd28;
    localparam out_op_execute1 = 6'd29;
    localparam stop_op1 = 6'd30;
    localparam stop_op2 = 6'd31;
    localparam stop_op3 = 6'd32;
    localparam mem_write_alu2 = 6'd33;
    localparam in_op_execute2 = 6'd34;
    localparam check_addr1 = 6'd35;
    localparam check_addr2 = 6'd36;
    localparam check_addr3 = 6'd37;
    localparam check_addr4 = 6'd38;
    localparam check_addr5 = 6'd39;  
    localparam check_addr6 = 6'd40; 
    localparam out_op_execute2 = 6'd41;
    localparam wait_mem8 = 6'd42;
    localparam wait_mem9 = 6'd43;
    localparam wait_mem10 = 6'd44;
    localparam stopped = 6'd45;

    localparam fetch2 = 6'd46;
    localparam wait_mem2w = 6'd47;
    localparam load_ir_low = 6'd48;
    localparam load_mdr2 = 6'd49;

    localparam beq_wait_a = 6'd50;
    localparam beq_read_a = 6'd51;
    localparam beq_wait_c = 6'd52;
    localparam beq_read_c = 6'd53;
    localparam beq_cmp = 6'd54;
    localparam beq_latch_a = 6'd62;

    localparam jsr_prep = 6'd55;
    localparam jsr_write = 6'd56;
    localparam rts_dec = 6'd57;
    localparam rts_set_addr = 6'd58;
    localparam rts_wait = 6'd59;
    localparam rts_read = 6'd60;
    localparam rts_load_pc = 6'd61;

    localparam MOV = 4'b0000;
    localparam ADD = 4'b0001;
    localparam SUB = 4'b0010;
    localparam MUL = 4'b0011;
    localparam DIV = 4'b0100;
    localparam IN = 4'b0111;
    localparam OUT = 4'b1000;
    localparam STOP = 4'b1111;
    localparam BEQ = 4'b0101;
    localparam JMP = 4'b0110;
    localparam JSR = 4'b1001;
    localparam RTS = 4'b1010;
    
    // PC    
    reg [5:0] pc_in;
    wire [5:0] pc_out;
    reg pc_cl, pc_ld, pc_inc, pc_dec, pc_sr, pc_ir, pc_sl, pc_il;

    register #(.DATA_WIDTH(6)) PC(
        .clk(clk), 
        .rst_n(rst_n),  
        .cl(pc_cl), 
        .ld(pc_ld), 
        .in(pc_in), 
        .inc(pc_inc), 
        .dec(pc_dec), 
        .sr(pc_sr), 
        .ir(pc_ir), 
        .sl(pc_sl), 
        .il(pc_il), 
        .out(pc_out)
    );

    // SP
    reg [5:0] sp_in;
    wire [5:0] sp_out;
    reg sp_cl, sp_ld, sp_inc, sp_dec, sp_sr, sp_ir, sp_sl, sp_il;

    register #(.DATA_WIDTH(6)) SP(
        .clk(clk), 
        .rst_n(rst_n), 
        .cl(sp_cl), 
        .ld(sp_ld), 
        .in(sp_in), 
        .inc(sp_inc), 
        .dec(sp_dec), 
        .sr(sp_sr), 
        .ir(sp_ir), 
        .sl(sp_sl), 
        .il(sp_il), 
        .out(sp_out)
    );

    // IR
    reg [31:0] ir_in;
    wire [31:0] ir_out;
    reg ir_cl, ir_ld, ir_inc, ir_dec, ir_sr, ir_ir, ir_sl, ir_il;

    register #(.DATA_WIDTH(32)) IR(
        .clk(clk), 
        .rst_n(rst_n), 
        .cl(ir_cl), 
        .ld(ir_ld), 
        .in(ir_in), 
        .inc(ir_inc), 
        .dec(ir_dec), 
        .sr(ir_sr), 
        .ir(ir_ir), 
        .sl(ir_sl), 
        .il(ir_il), 
        .out(ir_out)
    );

    // MAR
    reg [5:0] mar_in;
    wire [5:0] mar_out;
    reg mar_cl, mar_ld, mar_inc, mar_dec, mar_sr, mar_ir, mar_sl, mar_il;

    register #(.DATA_WIDTH(6)) MAR(
        .clk(clk), 
        .rst_n(rst_n), 
        .cl(mar_cl), 
        .ld(mar_ld), 
        .in(mar_in), 
        .inc(mar_inc), 
        .dec(mar_dec), 
        .sr(mar_sr), 
        .ir(mar_ir), 
        .sl(mar_sl), 
        .il(mar_il), 
        .out(mar_out)
    );

    // MDR
    reg [15:0] mdr_in;
    wire [15:0] mdr_out;
    reg mdr_cl, mdr_ld, mdr_inc, mdr_dec, mdr_sr, mdr_ir, mdr_sl, mdr_il;

    register #(.DATA_WIDTH(16)) MDR(
        .clk(clk), 
        .rst_n(rst_n), 
        .cl(mdr_cl), 
        .ld(mdr_ld), 
        .in(mdr_in), 
        .inc(mdr_inc), 
        .dec(mdr_dec), 
        .sr(mdr_sr), 
        .ir(mdr_ir), 
        .sl(mdr_sl), 
        .il(mdr_il), 
        .out(mdr_out)
    );

    // ACC
    reg [15:0] acc_in;
    wire [15:0] acc_out;
    reg acc_cl, acc_ld, acc_inc, acc_dec, acc_sr, acc_ir, acc_sl, acc_il;

    register #(.DATA_WIDTH(16)) ACC(
        .clk(clk), 
        .rst_n(rst_n), 
        .cl(acc_cl), 
        .ld(acc_ld), 
        .in(acc_in), 
        .inc(acc_inc), 
        .dec(acc_dec), 
        .sr(acc_sr), 
        .ir(acc_ir), 
        .sl(acc_sl), 
        .il(acc_il), 
        .out(acc_out)
    );

    reg [DATA_WIDTH-1:0] out_reg, out_next;
    reg [5:0] state_reg, state_next;
    reg status_reg, status_next;
    reg [2:0] alu_oc;
    reg [DATA_WIDTH-1:0] alu_a, alu_b;
    wire [DATA_WIDTH-1:0] alu_f;

    alu #(16) ALU(
        .oc(alu_oc), 
        .a(alu_a), 
        .b(alu_b), 
        .f(alu_f)
    );

    wire i_d1, i_d2, i_d3;
    wire [3:0] oc;
    assign oc = ir_out[31:28];

    wire [3:0] oc_w1;
    wire [3:0] z_w1;

    assign oc_w1 = mdr_out[15:12];
    assign z_w1  = mdr_out[3:0];

    wire imm_mode_w1;
    assign imm_mode_w1 = ((oc_w1 == ADD) || (oc_w1 == SUB) || (oc_w1 == MUL)) && (z_w1 == 4'b0000);

    wire imm_mode;
    assign imm_mode = ((oc == ADD) || (oc == SUB) || (oc == MUL)) && (ir_out[19:16] == 4'b0000);

    wire needs_word2_w1;
    assign needs_word2_w1 = (oc_w1 == BEQ) || (oc_w1 == JMP) || imm_mode_w1;

    reg [2:0] addr_op1_reg, addr_op2_reg, addr_op3_reg;
    reg [2:0] addr_op1_next, addr_op2_next, addr_op3_next;

    assign out = out_reg;
    assign pc = pc_out;
    assign sp = sp_out;
    assign addr = mar_out;
    assign data = mdr_out;
    assign i_d1 = ir_out[27];
    assign i_d2 = ir_out[23];
    assign i_d3 = ir_out[19];
    assign status = status_reg;

    always @(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            out_reg <= {DATA_WIDTH{1'b0}};
            state_reg <= 6'd0;
            addr_op1_reg <= 3'd0;
            addr_op2_reg <= 3'd0;
            addr_op3_reg <= 3'd0;
            status_reg <= 1'b0;
        end
        else begin
            out_reg <= out_next;
            state_reg <= state_next;
            addr_op1_reg <= addr_op1_next;
            addr_op2_reg <= addr_op2_next;
            addr_op3_reg <= addr_op3_next;
            status_reg <= status_next;
        end
    end

    always @(*) begin

        state_next = state_reg;
        out_next = out_reg;
        addr_op1_next = addr_op1_reg;
        addr_op2_next = addr_op2_reg;
        addr_op3_next = addr_op3_reg;
        status_next = 1'b0;
        
        // PC
        pc_ld  = 1'b0;
        pc_cl  = 1'b0;
        pc_inc = 1'b0;
        pc_dec = 1'b0;
        pc_sr  = 1'b0;
        pc_ir  = 1'b0;
        pc_sl  = 1'b0;
        pc_il  = 1'b0;
        pc_in  = {ADDR_WIDTH{1'b0}};

        // SP
        sp_ld  = 1'b0;
        sp_cl  = 1'b0;
        sp_inc = 1'b0;
        sp_dec = 1'b0;
        sp_sr  = 1'b0;
        sp_ir  = 1'b0;
        sp_sl  = 1'b0;
        sp_il  = 1'b0;
        sp_in  = {ADDR_WIDTH{1'b0}};

        // IR
        ir_ld  = 1'b0;
        ir_cl  = 1'b0;
        ir_inc = 1'b0;
        ir_dec = 1'b0;
        ir_sr  = 1'b0;
        ir_ir  = 1'b0;
        ir_sl  = 1'b0;
        ir_il  = 1'b0;
        ir_in  = {32{1'b0}};

        // MAR
        mar_ld  = 1'b0;
        mar_cl  = 1'b0;
        mar_inc = 1'b0;
        mar_dec = 1'b0;
        mar_sr  = 1'b0;
        mar_ir  = 1'b0;
        mar_sl  = 1'b0;
        mar_il  = 1'b0;
        mar_in  = {ADDR_WIDTH{1'b0}};

        // MDR
        mdr_ld  = 1'b0;
        mdr_cl  = 1'b0;
        mdr_inc = 1'b0;
        mdr_dec = 1'b0;
        mdr_sr  = 1'b0;
        mdr_ir  = 1'b0;
        mdr_sl  = 1'b0;
        mdr_il  = 1'b0;
        mdr_in  = {DATA_WIDTH{1'b0}};

        // ACC
        acc_ld  = 1'b0;
        acc_cl  = 1'b0;
        acc_inc = 1'b0;
        acc_dec = 1'b0;
        acc_sr  = 1'b0;
        acc_ir  = 1'b0;
        acc_sl  = 1'b0;
        acc_il  = 1'b0;
        acc_in  = {DATA_WIDTH{1'b0}};

        // WE
        we = 1'b0;

        // ALU
        alu_oc = 3'b000;
        alu_a  = {DATA_WIDTH{1'b0}};
        alu_b  = {DATA_WIDTH{1'b0}};


        case(state_reg)

            reset: begin
                pc_ld = 1'b1;
                pc_in = 6'd8;
                sp_ld = 1'b1;
                sp_in = {ADDR_WIDTH{1'b1}};
                state_next = fetch1;
            end

            fetch1: begin
                mar_ld = 1'b1;
                mar_in = pc_out;
                pc_inc = 1'b1;
                state_next = wait_mem1;
            end
            
            wait_mem1: begin
                state_next = load_mdr;
            end
            
            load_mdr: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = load_ir;
            end
            
            load_ir: begin
                ir_ld = 1'b1;
                ir_in = {mdr_out, {16'd0}};

                if (needs_word2_w1) state_next = fetch2;
                else state_next = wait_mem3;
            end

            fetch2: begin
                mar_ld = 1'b1;
                mar_in = pc_out;
                pc_inc = 1'b1;
                state_next = wait_mem2w;
            end

            wait_mem2w: begin
                state_next = load_mdr2;
            end

            load_mdr2: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = load_ir_low;
            end
            
            load_ir_low: begin
                ir_ld = 1'b1;
                ir_in = {ir_out[31:16], mdr_out};
                state_next = decode1;
            end     

            wait_mem3: begin
                state_next = decode1;
            end

            decode1: begin
                if (ir_out[27]) begin
                    mar_ld = 1'b1;
                    mar_in = ir_out[26:24];
                    state_next = wait_mem2;
                end
                else begin 
                    state_next = load_addrOp1;
                end
                
            end
            
            wait_mem2: begin
                state_next = check_addr1;  
            end
            
            check_addr1: begin         
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = load_addrOp1;
            end
 
            load_addrOp1: begin
                if(ir_out[27]) begin
                    addr_op1_next = mdr_out;
                end
                else begin
                    addr_op1_next =  ir_out[26:24];
                end
                state_next = decode2;
            end
            
            decode2: begin
                if (ir_out[23]) begin
                    mar_ld = 1'b1;
                    mar_in = ir_out[22:20];
                    state_next = wait_mem4;
                end
                else begin
                    state_next = load_addrOp2;
                end
            end
            
            wait_mem4: begin
                state_next = check_addr3;  
            end
            
            check_addr3: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = load_addrOp2;
            end
            
            load_addrOp2: begin
                if(ir_out[23]) begin
                    addr_op2_next = mdr_out;
                end
                else begin
                    addr_op2_next =  ir_out[22:20];
                end
                state_next = decode3;
            end
        
            decode3: begin
                if (ir_out[19]) begin
                    mar_ld = 1'b1;
                    mar_in = ir_out[18:16];
                    state_next = wait_mem6;
                end
                else begin
                    state_next = load_addrOp3;
                end
            end
            
            wait_mem6: begin
                state_next = check_addr5;  
            end
            
            check_addr5: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = load_addrOp3;
            end
            
            load_addrOp3: begin
                if(ir_out[19]) begin
                    addr_op3_next = mdr_out;
                end
                else begin
                    addr_op3_next =  ir_out[18:16];
                end
                state_next = execute;
            end
            
            execute: begin
                case (oc)
                    
                    MOV: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op2_reg};
                        state_next = wait_mem7;
                    end
                    
                    ADD: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op2_reg};
                        state_next = wait_mem8;
                    end

                    SUB: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op2_reg};
                        state_next = wait_mem8;
                    end

                    MUL: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op2_reg};
                        state_next = wait_mem8;
                    end

                    DIV: begin
                        state_next = fetch1;
                    end

                    IN: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op1_reg};
                        status_next = 1'b1;
                        if (control) begin
                            state_next = in_op_execute1;
                        end
                        else begin
                            state_next = execute;
                        end
                    end

                    OUT: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op1_reg};
                        state_next = wait_mem5;
                    end

                    STOP: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op1_reg};
                        state_next = stop_op1;
                    end

                    BEQ: begin
                        mar_ld = 1'b1;
                        mar_in = {3'b000, addr_op1_reg};
                        state_next = beq_wait_a;
                    end

                    JMP: begin
                        pc_ld = 1'b1;
                        pc_in = ir_out[ADDR_WIDTH-1:0];
                        state_next = fetch1;
                    end

                    JSR: begin
                        state_next = jsr_prep;
                    end

                    RTS: begin
                        state_next = rts_dec;
                    end

                    default: state_next = fetch1;

                endcase
            end

            wait_mem7: begin
                state_next = mov_op;
            end
            
            mov_op: begin
                if(addr_op3_reg == 4'b0000) begin
                    mdr_ld = 1'b1;
                    mdr_in = mem;
                    state_next = mov_op_execute1;
                end
                else
                    state_next = fetch1;
            end
            
            mov_op_execute1: begin
                mar_ld = 1'b1;
                mar_in = addr_op1_reg;
                state_next = mov_op_execute2;
            end
            
            mov_op_execute2: begin
                we = 1'b1;
                state_next = fetch1;
            end
            
            wait_mem8: begin
                state_next = add_op;
            end
            
            add_op: begin
                acc_ld = 1'b1;
                acc_in = mem;

                if (imm_mode) begin
                    state_next = alu_execute1;
                end else begin
                    mar_ld = 1'b1;
                    mar_in = addr_op3_reg;
                    state_next = wait_mem9;
                end
            end
            
            wait_mem9: begin
                state_next = add_op_execute1;
            end
            
            add_op_execute1: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = alu_execute1;
            end
            
            alu_execute1: begin
                alu_a = acc_out;

                if (imm_mode) begin
                    alu_b = ir_out[15:0];
                end else begin
                    alu_b = mdr_out;
                end

                case(ir_out[31:28])
                    4'b0001: alu_oc = 3'b000;
                    4'b0010: alu_oc = 3'b001;
                    4'b0011: alu_oc = 3'b010;
                    4'b0100: alu_oc = 3'b011;
                endcase

                mdr_ld = 1'b1;
                mdr_in = alu_f;
                state_next = mem_write_alu1;
            end
            
            mem_write_alu1: begin
                mar_ld = 1'b1;
                mar_in = addr_op1_reg;
                
                state_next = wait_mem10;
            end
            
            wait_mem10: begin
                state_next = mem_write_alu2;
            end

            mem_write_alu2: begin
                we = 1'b1;
                state_next = fetch1;
            end
            
            in_op_execute1: begin
                mdr_ld = 1'b1;
                mdr_in = in;
                state_next = in_op_execute2;
            end
            
            in_op_execute2: begin
                we = 1'b1;
                state_next = fetch1;
            end
            
            wait_mem5: begin
                state_next = out_op_execute1;
            end
            
            out_op_execute1: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = out_op_execute2;
            end
            
            out_op_execute2: begin
                out_next = mdr_out;
                state_next = fetch1;
            end
            
            stop_op1: begin
                if(addr_op1_reg != 3'b000) begin
                    out_next = mem;
                end
                mar_ld = 1'b1;
                mar_in = addr_op2_reg;
                state_next = stop_op2;
            end
            
            stop_op2: begin
                if(addr_op2_reg != 3'b000) begin
                    out_next = mem;
                end
                mar_ld = 1'b1;
                mar_in = addr_op3_reg;
                state_next = stop_op3;
            end
            
            stop_op3: begin
                if(addr_op3_reg != 3'b000) begin
                    out_next = mem;
                end
                state_next = stopped;
            end

            stopped: begin
                state_next = stopped;
            end

            beq_wait_a: begin
                state_next = beq_read_a;
            end

            beq_read_a: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = beq_latch_a;
            end

            beq_latch_a: begin
                acc_ld = 1'b1;
                acc_in = mdr_out;

                mar_ld = 1'b1;
                mar_in = {3'b000, addr_op2_reg};
                state_next = beq_wait_c;
            end

            beq_wait_c: begin
                state_next = beq_read_c;
            end

            beq_read_c: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = beq_cmp;
            end

            beq_cmp: begin
                if (acc_out == mdr_out) begin
                    pc_ld = 1'b1;
                    pc_in = ir_out[ADDR_WIDTH-1:0];
                end
                state_next = fetch1;
            end

            jsr_prep: begin
                mar_ld = 1'b1;
                mar_in = sp_out;

                mdr_ld = 1'b1;
                mdr_in = pc_out;

                state_next = jsr_write;
            end

            jsr_write: begin
                we = 1'b1;
                sp_dec = 1'b1;

                pc_ld = 1'b1;
                pc_in = ir_out[16 + ADDR_WIDTH-1 : 16];

                state_next = fetch1;
            end

            rts_dec: begin
                sp_inc = 1'b1;
                state_next = rts_set_addr;
            end

            rts_set_addr: begin
                mar_ld = 1'b1;
                mar_in = sp_out;
                state_next = rts_wait;
            end

            rts_wait: begin
                state_next = rts_read;
            end

            rts_read: begin
                mdr_ld = 1'b1;
                mdr_in = mem;
                state_next = rts_load_pc;
            end

            rts_load_pc: begin
                pc_ld = 1'b1;
                pc_in = mdr_out[ADDR_WIDTH-1:0];
                state_next = fetch1;
            end

            default : state_next = fetch1;

            endcase

    end

endmodule
