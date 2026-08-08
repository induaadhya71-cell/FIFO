```verilog
`timescale 1ns/1ps

module sync_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH      = 8;
    parameter ADDR_WIDTH = 3;

    reg clk;
    reg reset;

    reg                  wr_en;
    reg                  rd_en;
    reg [DATA_WIDTH-1:0] din;

    wire [DATA_WIDTH-1:0] dout;
    wire                  full;
    wire                  empty;

    integer pass_count;
    integer fail_count;

    // ------------------------------------------------
    // DUT
    // ------------------------------------------------
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .clk(clk),
        .reset(reset),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // ------------------------------------------------
    // Clock generation
    // ------------------------------------------------
    initial begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end

    // ------------------------------------------------
    // Write task
    // ------------------------------------------------
    task write_fifo;
        input [DATA_WIDTH-1:0] data;
        begin

            @(negedge clk);

            wr_en = 1'b1;
            rd_en = 1'b0;
            din   = data;

            @(negedge clk);

            wr_en = 1'b0;
            din   = 0;

        end
    endtask

    // ------------------------------------------------
    // Read task
    // ------------------------------------------------
    task read_fifo;
        input [DATA_WIDTH-1:0] expected_data;
        begin

            @(negedge clk);

            wr_en = 1'b0;
            rd_en = 1'b1;

            @(posedge clk);
            #1;

            if (dout == expected_data) begin
                $display(
                    "PASS: Read data = %h, Expected = %h",
                    dout,
                    expected_data
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: Read data = %h, Expected = %h",
                    dout,
                    expected_data
                );
                fail_count = fail_count + 1;
            end

            @(negedge clk);

            rd_en = 1'b0;

        end
    endtask

    // ------------------------------------------------
    // Main test
    // ------------------------------------------------
    initial begin

        // Waveform generation
        $dumpfile("fifo.vcd");
        $dumpvars(0, sync_fifo_tb);

        // Initialize
        reset = 1'b1;
        wr_en = 1'b0;
        rd_en = 1'b0;
        din   = 0;

        pass_count = 0;
        fail_count = 0;

        $display("----------------------------------------");
        $display("FIFO CONTROLLER SIMULATION");
        $display("----------------------------------------");

        // Reset
        #12;
        reset = 1'b0;

        // ------------------------------------------------
        // Test 1: FIFO should initially be empty
        // ------------------------------------------------
        #2;

        if (empty) begin
            $display("PASS: FIFO is empty after reset");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: FIFO is not empty after reset");
            fail_count = fail_count + 1;
        end

        // ------------------------------------------------
        // Test 2: Write data
        // ------------------------------------------------
        $display("");
        $display("Writing data into FIFO...");

        write_fifo(8'h11);
        write_fifo(8'h22);
        write_fifo(8'h33);
        write_fifo(8'h44);

        if (!empty) begin
            $display("PASS: FIFO contains data");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: FIFO should contain data");
            fail_count = fail_count + 1;
        end

        // ------------------------------------------------
        // Test 3: Read data in FIFO order
        // ------------------------------------------------
        $display("");
        $display("Reading data from FIFO...");

        read_fifo(8'h11);
        read_fifo(8'h22);
        read_fifo(8'h33);
        read_fifo(8'h44);

        // ------------------------------------------------
        // Test 4: FIFO should be empty
        // ------------------------------------------------
        #2;

        if (empty) begin
            $display("PASS: FIFO is empty after reading all data");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: FIFO should be empty");
            fail_count = fail_count + 1;
        end

        // ------------------------------------------------
        // Test 5: Fill FIFO
        // ------------------------------------------------
        $display("");
        $display("Filling FIFO...");

        write_fifo(8'hA1);
        write_fifo(8'hA2);
        write_fifo(8'hA3);
        write_fifo(8'hA4);
        write_fifo(8'hA5);
        write_fifo(8'hA6);
        write_fifo(8'hA7);
        write_fifo(8'hA8);

        #2;

        if (full) begin
            $display("PASS: FIFO full flag asserted");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: FIFO full flag not asserted");
            fail_count = fail_count + 1;
        end

        // ------------------------------------------------
        // Final result
        // ------------------------------------------------
        $display("");
        $display("----------------------------------------");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);
        $display("----------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        #10;

        $finish;

    end

endmodule
```
