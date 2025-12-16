module opt_model (
    input  wire       CLK,
    input  wire       LOAD,
    input  wire [2:0] LOAD_VAL,
    input  wire       UP_DOWN,
    input  wire       CARRY_IN,
    output reg  [2:0] Q
);
    reg [2:0] q_s0;
    reg       load_s0, updn_s0, cin_s0;
    reg [2:0] load_val_s0;

    always @(posedge CLK) begin
        q_s0        <= Q;         
        load_s0     <= LOAD;
        updn_s0     <= UP_DOWN;
        cin_s0      <= CARRY_IN;
        load_val_s0 <= LOAD_VAL;
    end

    wire [2:0] delta_s1 = 3'b001 + {2'b00, cin_s0}; 

    reg [2:0] inc_s1, dec_s1;
    reg       load_s1, updn_s1;
    reg [2:0] load_val_s1;

    always @(posedge CLK) begin
        inc_s1      <= q_s0 + delta_s1;
        dec_s1      <= q_s0 - delta_s1;
        load_s1     <= load_s0;
        updn_s1     <= updn_s0;
        load_val_s1 <= load_val_s0;
    end

    wire [2:0] nxt_s2 = updn_s1 ? inc_s1 : dec_s1;

    always @(posedge CLK) begin
        if (load_s1)
            Q <= load_val_s1;
        else
            Q <= nxt_s2;
    end
endmodule
