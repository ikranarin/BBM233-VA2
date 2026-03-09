module dff (
    input D,      // Data input
    input CLK,    // Clock input
    input RESET,  // Asynchronous reset, active high
    output reg Q  // Output
);
    // Rising-edge triggered D flip-flop with asynchronous active-high reset
    always @(posedge CLK or posedge RESET) begin
        if (RESET)
            Q <= 1'b0;   // Reset clears the output
        else
            Q <= D;      // On clock edge, latch input D
    end
endmodule
