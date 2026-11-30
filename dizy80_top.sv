`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.10.2026 23:11:23
// Design Name: 
// Module Name: dizy80_top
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
module dizy80atop (
    input  wire        clk,
    input  wire        rst,
    input  wire [79:0] key,
    input  wire [79:0] iv,

    output wire [119:0] final_state,
    output wire [79:0]  keystream,

    output reg         done,
    output wire        busy
);

    // Top-level FSM states
    localparam IDLE       = 2'b00,
               WAIT_STATE = 2'b01,
               START_KS   = 2'b10,
               WAIT_KS    = 2'b11;

    reg [1:0] ps, ns;

    // Handshake signals
    wire state_done;
    wire ks_done;
   // wire ks_busy;
    wire ks_start;

    // Generate one-cycle start pulse for keystream module
    assign ks_start = (ps == START_KS);

    // Busy signal
    assign busy = (ps != IDLE) && !done;

    // -----------------------------------------
    // Module 1: State generation
    // -----------------------------------------

    dizya80 state_generation (
        .clk         (clk),
        .rst         (rst),
        .key         (key),
        .iv          (iv),
        .done        (state_done),
        .final_state (final_state)
    );

    // -----------------------------------------
    // Module 2: Keystream generation
    // -----------------------------------------

    dizya80_keystream keystream_generation (
        .clk         (clk),
        .rst         (rst),
        .start       (ks_start),
        .final_state (final_state),
        .keystream   (keystream),
        .done        (ks_done)
      //  .busy        (ks_busy)
    );

    // -----------------------------------------
    // Top-level FSM state register
    // -----------------------------------------

    always @(posedge clk or posedge rst) begin
        if (rst)
            ps <= IDLE;
        else
            ps <= ns;
    end

    // -----------------------------------------
    // Next-state logic
    // -----------------------------------------

    always @(*) begin
        ns = ps;

        case (ps)

            IDLE: begin
                ns = WAIT_STATE;
            end

            WAIT_STATE: begin
                if (state_done)
                    ns = START_KS;
            end

            START_KS: begin
                ns = WAIT_KS;
            end

            WAIT_KS: begin
                if (ks_done)
                    ns = IDLE;
            end

            default: begin
                ns = IDLE;
            end

        endcase
    end

    // -----------------------------------------
    // Top-level done register
    // -----------------------------------------

    always @(posedge clk or posedge rst) begin
        if (rst)
            done <= 1'b0;
        else if (ks_done)
            done <= 1'b1;
    end

endmodule