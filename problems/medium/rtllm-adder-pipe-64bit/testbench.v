`timescale 1 ps/1 ps

// ----------------- Random stimulus generator -----------------
module stimulus_gen #(parameter WIDTH=64) (
    input  wire              clk,
    input  wire              load_new,  // load new test vector on this cycle
    output reg  [WIDTH-1:0]  x
);
    initial x = {WIDTH{1'b0}};

    always @(posedge clk) begin
        if (load_new) begin
            x <= $random;
        end
    end
endmodule


// ----------------- Testbench -----------------
module tb();

    // ------------- Clock & reset -------------
    reg clk = 0;
    initial forever #5 clk = ~clk; // 10 ps period

    reg rst = 1; // active-high TB reset
    initial begin
        #12 rst = 0; // deassert shortly after first clock edge
    end

    // ------------- Params (same style) -------------
    localparam WIDTH_A         = 64;
    localparam OUT_WIDTH       = 65;
    localparam MAX_WAIT_CYCLES = 50;
    localparam TOTAL_VECTORS   = 200;

    // ------------- Stimulus & DUT I/O -------------
    wire [WIDTH_A-1:0] A, B;
    wire [OUT_WIDTH-1:0] out_opt, out_unopt;
    wire                 oen_opt,  oen_unopt;
    reg  load_new = 0;  // drives i_en on DUTs

    // ------------- Bookkeeping -------------
    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;

    // Golden reference per vector (captured at LOAD_VECTOR)
    reg [WIDTH_A-1:0] A_cap, B_cap;
    reg [OUT_WIDTH-1:0] golden;

    // Per-vector completion flags
    reg opt_done, unopt_done;

    // ------------- State machine (same structure) -------------
    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE;
    reg [1:0] next_state;

    // ------------- Waves -------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst,
                     A, B,
                     out_opt, out_unopt,
                     oen_opt, oen_unopt,
                     state, test_vector, wait_cycles,
                     A_cap, B_cap, golden,
                     opt_done, unopt_done);
    end

    // ------------- Stimulus generators -------------
    stimulus_gen #(WIDTH_A) gen_a (
        .clk(clk),
        .load_new(load_new),
        .x(A)
    );

    stimulus_gen #(WIDTH_A) gen_b (
        .clk(clk),
        .load_new(load_new),
        .x(B)
    );

    // ------------- DUTs -------------
    opt_model opt (
        .clk   (clk),
        .rst_n (~rst),
        .i_en  (load_new),
        .adda  (A),
        .addb  (B),
        .result(out_opt),
        .o_en  (oen_opt)
    );

    // Reference / unoptimized model with SAME interface.
    // If your unopt has different latency, this TB will still work.
    unopt_model unopt (
        .clk   (clk),
        .rst_n (~rst),
        .i_en  (load_new),
        .adda  (A),
        .addb  (B),
        .result(out_unopt),
        .o_en  (oen_unopt)
    );

    // ------------- Next-state logic -------------
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (!rst && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
            end

            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end

            WAIT_MATCH: begin
                // Done when BOTH DUTs have produced and been checked OR timeout
                if ((opt_done && unopt_done) || (wait_cycles >= MAX_WAIT_CYCLES))
                    next_state = VECTOR_DONE;
            end

            VECTOR_DONE: begin
                if (test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
                else
                    next_state = IDLE;
            end
        endcase
    end

    // ------------- Sequential part (same style) -------------
    always @(posedge clk) begin
        if (rst) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;
            A_cap        <= {WIDTH_A{1'b0}};
            B_cap        <= {WIDTH_A{1'b0}};
            golden       <= {OUT_WIDTH{1'b0}};
            opt_done     <= 1'b0;
            unopt_done   <= 1'b0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;

            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new    <= 0;
                    opt_done    <= 1'b0;
                    unopt_done  <= 1'b0;
                end

                LOAD_VECTOR: begin
                    // Pulse i_en one cycle and capture operands/golden
                    load_new   <= 1;
                    wait_cycles<= 0;
                    opt_done   <= 1'b0;
                    unopt_done <= 1'b0;
                    test_vector<= test_vector + 1;

                    // Capture the operands that will be launched this cycle
                    A_cap  <= A;
                    B_cap  <= B;
                    golden <= {1'b0, A} + {1'b0, B};

                    $display("Time=%0t | Loading vector %0d | A=%016h B=%016h",
                             $time, test_vector + 1, A, B);
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    // Check OPT when it declares valid (once per vector)
                    if (oen_opt && !opt_done) begin
                        if (out_opt === golden) begin
                            $display("Time=%0t | Vec %0d | OPT  OK | A=%016h B=%016h | {C,S}={%b,%016h} (golden)",
                                     $time, test_vector, A_cap, B_cap,
                                     out_opt[OUT_WIDTH-1], out_opt[OUT_WIDTH-2:0]);
                        end else begin
                            $display("Time=%0t | Vec %0d | OPT  MISMATCH | A=%016h B=%016h | got={%b,%016h} exp={%b,%016h}",
                                     $time, test_vector, A_cap, B_cap,
                                     out_opt[OUT_WIDTH-1], out_opt[OUT_WIDTH-2:0],
                                     golden[OUT_WIDTH-1],  golden[OUT_WIDTH-2:0]);
                            errors <= errors + 1;
                        end
                        opt_done <= 1'b1;
                    end

                    // Check UNOPT when it declares valid (once per vector)
                    if (oen_unopt && !unopt_done) begin
                        if (out_unopt === golden) begin
                            $display("Time=%0t | Vec %0d | UNOPT OK | A=%016h B=%016h | {C,S}={%b,%016h} (golden)",
                                     $time, test_vector, A_cap, B_cap,
                                     out_unopt[OUT_WIDTH-1], out_unopt[OUT_WIDTH-2:0]);
                        end else begin
                            $display("Time=%0t | Vec %0d | UNOPT MISMATCH | A=%016h B=%016h | got={%b,%016h} exp={%b,%016h}",
                                     $time, test_vector, A_cap, B_cap,
                                     out_unopt[OUT_WIDTH-1], out_unopt[OUT_WIDTH-2:0],
                                     golden[OUT_WIDTH-1],    golden[OUT_WIDTH-2:0]);
                            errors <= errors + 1;
                        end
                        unopt_done <= 1'b1;
                    end

                    // Timeout reporting
                    if (wait_cycles >= MAX_WAIT_CYCLES && !(opt_done && unopt_done)) begin
                        $display("Time=%0t | Vec %0d | TIMEOUT after %0d cycles (opt_done=%b unopt_done=%b)",
                                 $time, test_vector, wait_cycles, opt_done, unopt_done);
                        // Count as an error if either side never produced
                        if (!opt_done || !unopt_done) errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total test vectors: %0d", TOTAL_VECTORS);
                        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
                        $display("Failed vectors (mismatch/timeout): %0d", errors);
                        $display("Success rate: %0.1f%%",
                                 (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                        $display("Total simulation cycles: %0d", total_cycles);
                        $display("Simulation finished at %0d ps", $time);
                        $display("=====================================");
                        $finish;
                    end
                end

            endcase
        end
    end

    // ------------- Global timeout guard -------------
    initial begin
      #10000000
        $display("GLOBAL TIMEOUT - Simulation took too long");
        $display("Completed %0d out of %0d vectors", test_vector, TOTAL_VECTORS);
        $display("Failed vectors: %0d", errors);
        $finish();
    end

endmodule
