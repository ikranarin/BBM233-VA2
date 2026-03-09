`timescale 1ns / 1ps

module machine_d_tb;
    // DUT inputs
    reg x;
    reg CLK;
    reg RESET;

    // DUT outputs
    wire F;
    wire [2:0] S;

    // Instantiate the DUT
    machine_d dut(
        .x(x),
        .CLK(CLK),
        .RESET(RESET),
        .F(F),
        .S(S)
    );

    // Clock generation: 10ns period
    initial CLK = 1'b0;
    always #5 CLK = ~CLK;

    // ----------------------------
    // Helper: expected next state
    // ----------------------------
    function [2:0] next_state;
        input [2:0] ps;
        input xb;
        begin
            case (ps)
                3'b000: next_state = (xb == 1'b0) ? 3'b001 : 3'b011;
                3'b001: next_state = (xb == 1'b0) ? 3'b000 : 3'b100;
                3'b010: next_state = (xb == 1'b0) ? 3'b001 : 3'b011;
                3'b011: next_state = (xb == 1'b0) ? 3'b110 : 3'b010;
                3'b100: next_state = (xb == 1'b0) ? 3'b110 : 3'b101;
                3'b101: next_state = (xb == 1'b0) ? 3'b000 : 3'b100;
                3'b110: next_state = 3'b000; // terminal state's outgoing transition
                default: next_state = 3'b000; // unused 111 -> safe recovery
            endcase
        end
    endfunction

    // ----------------------------
    // Helper: check Moore output F
    // ----------------------------
    task check_F;
        input [2:0] state_to_check;
        begin
            // Moore output: F=1 only when state is 110
            if (F !== (state_to_check == 3'b110)) begin
                $display("[FAIL] Time=%0t ns | State=%b | F=%b (expected %b)",
                         $time, state_to_check, F, (state_to_check == 3'b110));
                $stop;
            end
        end
    endtask

    // ----------------------------
    // Apply x and check transition
    // ----------------------------
    task step_and_check;
        input xb;
        input [2:0] expected_ps;
        input [2:0] expected_ns;
        begin
            // Check output in present state before clock edge
            #1;
            if (S !== expected_ps) begin
                $display("[FAIL] Time=%0t ns | Unexpected present state S=%b (expected %b)",
                         $time, S, expected_ps);
                $stop;
            end
            check_F(expected_ps);

            // Apply input and advance one clock
            x = xb;
            @(posedge CLK);
            #1;

            // Check next state after the clock edge
            if (S !== expected_ns) begin
                $display("[FAIL] Time=%0t ns | PS=%b x=%b | NS=%b (expected %b)",
                         $time, expected_ps, xb, S, expected_ns);
                $stop;
            end
            check_F(expected_ns);
        end
    endtask

    // ----------------------------
    // Bring FSM to a desired state
    // (using known transition paths)
    // ----------------------------
    task goto_state;
        input [2:0] target;
        begin
            // Always start from reset -> 000
            RESET = 1'b0;
            x     = 1'b0;

            // Trigger asynchronous reset (posedge RESET) and release
            #2  RESET = 1'b1;
            #2  RESET = 1'b0;

            // Wait a little for Q updates
            #1;
            if (S !== 3'b000) begin
                $display("[FAIL] After reset, S=%b (expected 000)", S);
                $stop;
            end
            check_F(3'b000);

            // Drive to target via short deterministic paths
            case (target)
                3'b000: begin end
                3'b001: begin
                    // 000 --x=0--> 001
                    step_and_check(1'b0, 3'b000, 3'b001);
                end
                3'b011: begin
                    // 000 --x=1--> 011
                    step_and_check(1'b1, 3'b000, 3'b011);
                end
                3'b010: begin
                    // 000 --1--> 011 --1--> 010
                    step_and_check(1'b1, 3'b000, 3'b011);
                    step_and_check(1'b1, 3'b011, 3'b010);
                end
                3'b100: begin
                    // 000 --0--> 001 --1--> 100
                    step_and_check(1'b0, 3'b000, 3'b001);
                    step_and_check(1'b1, 3'b001, 3'b100);
                end
                3'b101: begin
                    // 000 --0--> 001 --1--> 100 --1--> 101
                    step_and_check(1'b0, 3'b000, 3'b001);
                    step_and_check(1'b1, 3'b001, 3'b100);
                    step_and_check(1'b1, 3'b100, 3'b101);
                end
                3'b110: begin
                    // 000 --1--> 011 --0--> 110
                    step_and_check(1'b1, 3'b000, 3'b011);
                    step_and_check(1'b0, 3'b011, 3'b110);
                end
                default: begin
                    // Unused state: just keep at 000
                end
            endcase
        end
    endtask

    integer i;
    reg [2:0] ps;
    reg [2:0] ns0, ns1;

    initial begin
        // Initialize inputs
        x     = 1'b0;
        RESET = 1'b0;

        // Small delay before starting
        #1;

        // Test all states and both input values
        // States used: 000,001,010,011,100,101,110
        for (i = 0; i < 7; i = i + 1) begin
            case (i)
                0: ps = 3'b000;
                1: ps = 3'b001;
                2: ps = 3'b010;
                3: ps = 3'b011;
                4: ps = 3'b100;
                5: ps = 3'b101;
                6: ps = 3'b110;
            endcase

            ns0 = next_state(ps, 1'b0);
            ns1 = next_state(ps, 1'b1);

            // Move to present state
            goto_state(ps);

            // Check transitions for x=0 and x=1
            step_and_check(1'b0, ps, ns0);

            // Return to ps again (to test x=1 from same PS)
            goto_state(ps);
            step_and_check(1'b1, ps, ns1);
        end

        $display("[PASS] All state transitions and Moore output checks passed.");
        $finish;
    end
endmodule
