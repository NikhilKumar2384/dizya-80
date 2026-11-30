`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.10.2026 01:01:22
// Design Name: 
// Module Name: dizya80
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module dizya80 (
    input  wire        clk,
    input  wire        rst,
    input  wire [79:0] key,
    input  wire [79:0] iv,
    output reg         done,
    output reg [119:0] final_state
);

    localparam [2:0] IDLE           = 3'b000,
                     KEY_INIT       = 3'b001,
                     IV_INIT        = 3'b010,
                     R_ENTER_KEY_48 = 3'b011,
                     FINAL_ROUND    = 3'b100,
                     R_ENTER_KEY_32 = 3'b101,
                     INIT_DONE      = 3'b110;

    reg [2:0]  ps, ns;
    reg [4:0]  count;

    reg  [119:0] state_in;
    reg  [119:0] state_next;
    wire [119:0] state_out;

    integer i;

    // Combinational round function module
    round round_point (
        .state_in (state_in),
        .state_out(state_out)
    );

    // ========================================================
    // 1. FSM Present State Register
    // ========================================================
    always @(posedge clk or posedge rst) begin
        if (rst)
            ps <= IDLE;
        else
            ps <= ns;
    end

    // ========================================================
    // 2. Datapath State & Output Registers
    // ========================================================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state_in    <= 120'd0;
            final_state <= 120'd0;
            done        <= 1'b0;
        end
        else begin
            state_in <= state_next;

            if (ns == INIT_DONE) begin
                final_state <= state_next;
                done        <= 1'b1;
            end
        end
    end

    // ========================================================
    // 3. Dedicated Counter Update Block
    // ========================================================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 5'd0;
        end
        else begin
            if (ps == KEY_INIT || ps == IV_INIT) begin
                if (count == 5'd16)
                    count <= 5'd0;
                else
                    count <= count + 1'b1;
            end
            else begin
                count <= 5'd0;
            end
        end
    end

    // ========================================================
    // 4. Combinational Next-State & Datapath Logic
    // ========================================================
    always @(*) begin
        ns         = ps;
        state_next = state_in;

        case (ps)
            IDLE: begin
                state_next = 120'd0;
                ns         = KEY_INIT;
            end

            KEY_INIT: begin
                if (count == 5'd0) begin
                    // Inject 48-bit key
                    for (i = 0; i < 24; i = i + 1) begin
                        state_next[5*i + 3 +: 2] = state_in[5*i + 3 +: 2] ^ key[2*i +: 2];
                    end
                end
                else if (count == 5'd1) begin
                    // Inject remaining 32-bit key
                    for (i = 0; i < 16; i = i + 1) begin
                        state_next[5*i + 3 +: 2] = state_in[5*i + 3 +: 2] ^ key[48 + 2*i +: 2];
                    end
                end
                else begin
                    // Combinational round update for 15 cycles
                    state_next = state_out;
                end

                if (count == 5'd16)
                    ns = IV_INIT;
            end

            IV_INIT: begin
                if (count == 5'd0) begin
                    // Inject 48-bit IV
                    for (i = 0; i < 24; i = i + 1) begin
                        state_next[5*i + 3 +: 2] = state_in[5*i + 3 +: 2] ^ iv[2*i +: 2];
                    end
                end
                else if (count == 5'd1) begin
                    // Inject remaining 32-bit IV
                    for (i = 0; i < 16; i = i + 1) begin
                        state_next[5*i + 3 +: 2] = state_in[5*i + 3 +: 2] ^ iv[48 + 2*i +: 2];
                    end
                end
                else begin
                    // Combinational round update for 15 cycles
                    state_next = state_out;
                end

                if (count == 5'd16)
                    ns = R_ENTER_KEY_48;
            end

            R_ENTER_KEY_48: begin
                for (i = 0; i < 24; i = i + 1) begin
                    state_next[5*i + 3 +: 2] = state_in[5*i + 3 +: 2] ^ key[2*i +: 2];
                end
                ns = FINAL_ROUND;
            end

            FINAL_ROUND: begin
                state_next = state_out;
                ns         = R_ENTER_KEY_32;
            end

            R_ENTER_KEY_32: begin
                // Inject remaining 32 key bits
                for (i = 0; i < 16; i = i + 1) begin
                    state_next[5*i + 3 +: 2] = state_in[5*i + 3 +: 2] ^ key[48 + 2*i +: 2];
                end
                ns = INIT_DONE;
            end

            INIT_DONE: begin
                state_next = state_in;
                ns         = INIT_DONE;
            end

            default: begin
                ns         = IDLE;
                state_next = 120'd0;
            end
        endcase
    end

endmodule