`timescale 1ns / 1ps

module dizya80_keystream (
    input clk,
    input rst,
    input start,

    input [119:0] final_state,

    output reg [79:0] keystream,
    output reg done,
    output reg busy
);

    parameter IDLE    = 2'b00,
              CAPTURE = 2'b01,
              ROUND   = 2'b10;

    reg [1:0] ps, ns;

    reg [119:0] state_reg;
    wire [119:0] state_out;

    reg [3:0] round_count;
    reg [1:0] chunk_count;

    reg [23:0] ks_chunk;

    integer i;

    // Complete round function
    round round_point (
        .state_in(state_reg),
        .state_out(state_out)
    );

    // Extract 24 bits from current state
    // Assumed output selection: bits 0, 3, 6, ... 69
    always @(*) begin
        ks_chunk = 24'd0;

        for (i = 0; i < 24; i = i + 1) begin
            ks_chunk[23-i] = state_reg[3*i];
        end
    end

    // Sequential block
    always @(posedge clk or posedge rst) begin

        if (rst) begin
            ps          <= IDLE;
            state_reg   <= 120'd0;
            round_count <= 4'd0;
            chunk_count <= 2'd0;
            keystream   <= 80'd0;
            done        <= 1'b0;
            busy        <= 1'b0;
        end

        else begin

            ps   <= ns;
            done <= 1'b0;

            case (ps)

                IDLE: begin
                    if (start) begin
                        state_reg   <= final_state;
                        round_count <= 4'd0;
                        chunk_count <= 2'd0;
                        keystream   <= 80'd0;
                        busy        <= 1'b1;
                    end
                end

                CAPTURE: begin

                    case (chunk_count)

                        2'd0:
                            keystream[79:56] <= ks_chunk;

                        2'd1:
                            keystream[55:32] <= ks_chunk;

                        2'd2:
                            keystream[31:8] <= ks_chunk;

                        2'd3:
                            keystream[7:0] <= ks_chunk[23:16];

                    endcase

                    if (chunk_count == 2'd3) begin
                        done <= 1'b1;
                        busy <= 1'b0;
                    end

                    else begin
                        round_count <= 4'd0;
                    end

                end

                ROUND: begin

                    // One complete round per clock
                    state_reg <= state_out;

                    if (round_count == 4'd14) begin
                        round_count <= 4'd0;
                        chunk_count <= chunk_count + 1'b1;
                    end

                    else begin
                        round_count <= round_count + 1'b1;
                    end

                end

            endcase
        end
    end

    // Combinational next-state logic
    always @(*) begin

        ns = ps;

        case (ps)

            IDLE: begin
                if (start)
                    ns = CAPTURE;
            end

            CAPTURE: begin
                if (chunk_count == 2'd3)
                    ns = IDLE;
                else
                    ns = ROUND;
            end

            ROUND: begin
                if (round_count == 4'd14)
                    ns = CAPTURE;
            end

            default: begin
                ns = IDLE;
            end

        endcase
    end

endmodule

