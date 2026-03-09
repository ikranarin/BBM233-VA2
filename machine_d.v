module machine_d(
    input wire x,
    input wire CLK,
    input wire RESET,
    output wire F,
    output wire [2:0] S
);
    // Present state bits
    wire s2, s1, s0;

    // Next-state (D inputs)
    wire d2, d1, d0;

    // 3 D flip-flops store the 3-bit state
    dff ff2 (.D(d2), .CLK(CLK), .RESET(RESET), .Q(s2));
    dff ff1 (.D(d1), .CLK(CLK), .RESET(RESET), .Q(s1));
    dff ff0 (.D(d0), .CLK(CLK), .RESET(RESET), .Q(s0));

    // Expose state
    assign S = {s2, s1, s0};

    // Moore output: F=1 only in state 110
    assign F = s2 & s1 & ~s0;

    // Next-state logic (RESET forces next state to 000)
    assign d2 = RESET ? 1'b0 :
                ((s0 & s1 & ~x) |
                 (s0 & x  & ~s1) |
                 (s2 & ~s0 & ~s1));

    assign d1 = RESET ? 1'b0 :
                ((s0 & s1) |
                 (x & ~s0 & ~s2) |
                 (s2 & ~s0 & ~s1 & ~x));

    assign d0 = RESET ? 1'b0 :
                ((~s0 & ~s2) |
                 (x & ~s0 & ~s1));

endmodule
