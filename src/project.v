/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_custom_cpu8 (
    input  wire [7:0] ui_in,    // [7:4] opcode, [3:0] immediate
    output wire [7:0] uo_out,   // 8-bit Accumulator output
    input  wire [7:0] uio_in,   // External 8-bit data input
    output wire [7:0] uio_out,  // [3:0] PC, [4] Zero flag, [5] Carry flag
    output wire [7:0] uio_oe,   // 1 = output, 0 = input
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  reg [7:0] acc;
  reg [3:0] pc;
  reg       carry;
  reg [7:0] reg_r0;

  wire [3:0] opcode = ui_in[7:4];
  wire [3:0] imm    = ui_in[3:0];

  always @(posedge clk) begin
    if (!rst_n) begin
      acc    <= 8'd0;
      pc     <= 4'd0;
      carry  <= 1'b0;
      reg_r0 <= 8'd0;
    end else if (ena) begin
      pc <= pc + 4'd1;
      case (opcode)
        4'h0: ;                                        // NOP
        4'h1: acc <= {4'd0, imm};                      // LDI: Load 4-bit immediate
        4'h2: {carry, acc} <= acc + {4'd0, imm};       // ADDI: Add immediate
        4'h3: {carry, acc} <= acc - {4'd0, imm};       // SUBI: Subtract immediate
        4'h4: acc <= acc ^ {4'd0, imm};                // XORI: Bitwise XOR
        4'h5: acc <= acc << imm[2:0];                  // SHL: Shift left
        4'h6: reg_r0 <= acc;                           // STA: Store ACC to R0
        4'h7: {carry, acc} <= acc + reg_r0;            // ADDR: Add R0 to ACC
        4'h8: acc <= uio_in;                           // IN: Read external 8-bit bus
        4'h9: if (acc == 8'd0) pc <= imm;              // JZ: Jump if ACC == 0
        default: acc <= acc;
      endcase
    end
  end

  assign uo_out  = acc;
  assign uio_out = {2'b00, carry, (acc == 8'd0), pc};
  assign uio_oe  = 8'b0000_0000; // Keep uio as input (or set 8'h3F if driving flags/PC)

endmodule
