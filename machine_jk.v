module machine_jk(
    input wire x,
    input wire CLK,
    input wire RESET,
    output wire F,
    output wire [2:0] S
);
    // Present state bits
    wire s2, s1, s0;

    // Next-state (Qnext) signals
    wire d2, d1, d0;

    // JK excitation signals
    wire j2, k2, j1, k1, j0, k0;

    // State registers (3 JK flip-flops)
    jkff ff2 (.J(j2), .K(k2), .CLK(CLK), .RESET(RESET), .Q(s2));
    jkff ff1 (.J(j1), .K(k1), .CLK(CLK), .RESET(RESET), .Q(s1));
    jkff ff0 (.J(j0), .K(k0), .CLK(CLK), .RESET(RESET), .Q(s0));

    // Expose state
    assign S = {s2, s1, s0};

    // Moore output: F=1 only in state 110
    assign F = s2 & s1 & ~s0;

    // Next-state logic (RESET forces Qnext to 000)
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

    // JK excitation equations:
    // J = ~Q & Qnext
    // K =  Q & ~Qnext
    assign j2 = (~s2) & d2;
    assign k2 = ( s2) & (~d2);

    assign j1 = (~s1) & d1;
    assign k1 = ( s1) & (~d1);

    assign j0 = (~s0) & d0;
    assign k0 = ( s0) & (~d0);

endmodule
