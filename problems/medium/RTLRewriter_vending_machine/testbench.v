`timescale 1 ps/1 ps // time unit and precision for simulator

module stimulus_gen #(
    parameter DATA_WIDTH = 64,
    parameter K = 16
) (
    input  clk,
    output reg  resetn,
    input  use_fixed_pattern,  // New control signal
    input  [3:0] pattern_sel,  // New input to select which test pattern to use
    output reg [K*DATA_WIDTH-1:0] discountA,
    output reg [K*DATA_WIDTH-1:0] discountB,
    output reg [K*DATA_WIDTH-1:0] discountC,
    output reg [K*DATA_WIDTH-1:0] discountD,
    output reg                    condition,
    output reg                    sel
);

    // Initialize all signals
    initial begin
        discountA = 0;
        discountB = 0;
        discountC = 0;
        discountD = 0;
        condition = 0;
        sel       = 0;
        resetn = 0;
    end

    initial begin
        // resetn = 0;
        // condition = 0;
        #20 resetn = 1;  // Release reset after 20ps
    end

    // Define fixed test patterns
    always @(posedge clk) begin
        if (!resetn) begin
            discountA <= 0;
            discountB <= 0;
            discountC <= 0;
            discountD <= 0;
            condition <= 0;
            sel       <= 0;
        end
        else if (use_fixed_pattern) begin
            // Use one of several predefined test patterns based on pattern_sel
            case (pattern_sel)
                // Pattern 1: Basic test with sel=0, condition=0
                4'd0: begin
                    discountA <= 64'h0000000000000001;
                    discountB <= 64'h0000000000000002;
                    discountC <= 64'h0000000000000003;
                    discountD <= 64'h0000000000000004;
                    condition <= 1'b0;
                    sel       <= 1'b0;
                end
                
                // Pattern 2: Basic test with sel=1, condition=0
                4'd1: begin
                    discountA <= 64'h0000000000000010;
                    discountB <= 64'h0000000000000020;
                    discountC <= 64'h0000000000000030;
                    discountD <= 64'h0000000000000040;
                    condition <= 1'b0;
                    sel       <= 1'b1;
                end
                
                // Pattern 3: Testing with sel=0, condition=1
                4'd2: begin
                    discountA <= 64'h0000000000000100;
                    discountB <= 64'h0000000000000200;
                    discountC <= 64'h0000000000000300;
                    discountD <= 64'h0000000000000400;
                    condition <= 1'b1;
                    sel       <= 1'b0;
                end
                
                // Pattern 4: Testing with sel=1, condition=1
                4'd3: begin
                    discountA <= 64'h0000000000001000;
                    discountB <= 64'h0000000000002000;
                    discountC <= 64'h0000000000003000;
                    discountD <= 64'h0000000000004000;
                    condition <= 1'b1;
                    sel       <= 1'b1;
                end
                
                // Pattern 5: Edge case - all zeros
                4'd4: begin
                    discountA <= 64'h0000000000000000;
                    discountB <= 64'h0000000000000000;
                    discountC <= 64'h0000000000000000;
                    discountD <= 64'h0000000000000000;
                    condition <= 1'b0;
                    sel       <= 1'b0;
                end
                
                // Pattern 6: Edge case - all ones
                4'd5: begin
                    discountA <= {K*DATA_WIDTH{1'b1}};
                    discountB <= {K*DATA_WIDTH{1'b1}};
                    discountC <= {K*DATA_WIDTH{1'b1}};
                    discountD <= {K*DATA_WIDTH{1'b1}};
                    condition <= 1'b1;
                    sel       <= 1'b1;
                end
                
                // Pattern 7: Alternating bits in discount values
                4'd6: begin
                    discountA <= {K*DATA_WIDTH/2{2'b01}};
                    discountB <= {K*DATA_WIDTH/2{2'b10}};
                    discountC <= {K*DATA_WIDTH/2{2'b01}};
                    discountD <= {K*DATA_WIDTH/2{2'b10}};
                    condition <= 1'b0;
                    sel       <= 1'b1;
                end
                
                // Pattern 8: Test for state machine transitions
                4'd7: begin
                    discountA <= 64'h1111111111111111;
                    discountB <= 64'h2222222222222222;
                    discountC <= 64'h3333333333333333;
                    discountD <= 64'h4444444444444444;
                    // Toggle condition each cycle to test state transitions
                    condition <= ~condition;
                    sel       <= sel;
                end
                
                // Additional patterns can be defined as needed
                default: begin
                    discountA <= 64'hAAAAAAAAAAAAAAAA;
                    discountB <= 64'hBBBBBBBBBBBBBBBB;
                    discountC <= 64'hCCCCCCCCCCCCCCCC;
                    discountD <= 64'hDDDDDDDDDDDDDDDD;
                    condition <= 1'b0;
                    sel       <= 1'b0;
                end
            endcase
        end
        else begin
            // Original random behavior
            discountA <= $random;
            discountB <= $random;
            discountC <= $random;
            discountD <= $random;
            condition <= $random % 2;
            sel       <= $random % 2;
        end
    end

endmodule

module tb();

    // Parameters
    parameter DATA_WIDTH = 64;
    parameter K = 16;

    wire [K*DATA_WIDTH-1:0] discountA;
    wire [K*DATA_WIDTH-1:0] discountB;
    wire [K*DATA_WIDTH-1:0] discountC;
    wire [K*DATA_WIDTH-1:0] discountD;
    wire condition;
    wire sel;

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire resetn;
 
    reg use_fixed_pattern = 0;  
    reg [3:0] pattern_sel = 0; 
    

    wire [K*DATA_WIDTH-1:0] total_discount_opt, total_discount_unopt;
    wire sell_signal_opt, sell_signal_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 300;  // Increased to accommodate fixed patterns
    integer phase = 0;           // Testing phase tracking

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, discountA, discountB, discountC, discountD,
                     condition, sel,
                     total_discount_opt, total_discount_unopt,
                     sell_signal_opt, sell_signal_unopt,
                     use_fixed_pattern, pattern_sel, phase);
    end

    wire tb_match = (total_discount_opt === total_discount_unopt) && (sell_signal_opt === sell_signal_unopt);

    stimulus_gen #(.DATA_WIDTH(DATA_WIDTH), .K(K)) stim1 (
        .clk             (clk),
        .resetn          (resetn),
        .use_fixed_pattern(use_fixed_pattern),
        .pattern_sel     (pattern_sel),
        .discountA       (discountA),
        .discountB       (discountB),
        .discountC       (discountC),
        .discountD       (discountD),
        .condition       (condition),
        .sel             (sel)
    );

    opt_model opt_model (
        .clk          (clk),
        .reset        (~resetn),
        .condition    (condition),
        .sel          (sel),
        .discountA    (discountA),
        .discountB    (discountB),
        .discountC    (discountC),
        .discountD    (discountD),
        .total_discount(total_discount_opt),
        .sell_signal  (sell_signal_opt)
    );

    unopt_model unopt_model (
        .clk          (clk),
        .reset        (~resetn),
        .condition    (condition),
        .sel          (sel),
        .discountA    (discountA),
        .discountB    (discountB),
        .discountC    (discountC),
        .discountD    (discountD),
        .total_discount(total_discount_unopt),
        .sell_signal  (sell_signal_unopt)
    );

    initial begin
        // Wait for reset to complete
        @(posedge resetn);
        #30;  // Wait a few cycles after reset
        
        // Phase 1: Run fixed test patterns
        phase = 1;
        $display("Starting fixed pattern tests");
        use_fixed_pattern = 1;
        
        // Run through each pattern for 10 cycles each
        for (pattern_sel = 0; pattern_sel < 8; pattern_sel = pattern_sel + 1) begin
            $display("Testing pattern %0d", pattern_sel);
            repeat (10) @(posedge clk);
        end
        
        // Phase 2: Run random tests
        phase = 2;
        $display("Starting random pattern tests");
        use_fixed_pattern = 0;
        
        // Let the random tests run until the end of simulation
    end

    // Check for mismatches, print debug each clock cycle
    always @(posedge clk) begin
        clocks = clocks + 1;

        // Print signals each cycle
        $display("T=%0t C=%0d P%0d-%0d | r=%b c=%b s=%b | A=...%8h | B=...%8h | C=...%8h | D=...%8h | OPT=...%8h/%b | REF=...%8h/%b | %s",
         $time, clocks, phase, pattern_sel, resetn, condition, sel,
         discountA[31:0], discountB[31:0], discountC[31:0], discountD[31:0],
         total_discount_opt[31:0], sell_signal_opt,
         total_discount_unopt[31:0], sell_signal_unopt,
         tb_match ? "MATCH" : "ERROR");

        // Count mismatches
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
            $display("ERROR: Mismatch detected in Phase %0d, Pattern %0d", phase, pattern_sel);
        end

        // End after total_cycles
        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    // Safety timeout
    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish();
    end

endmodule