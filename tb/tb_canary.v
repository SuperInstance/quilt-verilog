// tb_canary.v -- the canary 0xe435d91d6d92a1d8, computed in simulation.
//
// FNV-1a 64 over type(1) || id(8 LE) || dials(16 x 2 LE) || neighbors(8*3 LE),
// for type 1, id 1, dials 1..16, neighbours 2,3,4 (65 bytes).
// This is testbench code. No module under rtl/ computes this hash.
`timescale 1ns/1ps
module tb_canary;
   reg [63:0] h;
   integer i;

   // feed the low n bytes of v, low byte first
   task mix(input [63:0] v, input integer n);
      integer k;
      begin
         for (k = 0; k < n; k = k + 1)
            h = (h ^ {56'h0, v[8*k +: 8]}) * 64'h00000100000001B3;
      end
   endtask

   initial begin
      h = 64'hCBF29CE484222325;
      mix(64'd1, 1);                               // type
      mix(64'd1, 8);                               // id
      for (i = 1; i <= 16; i = i + 1) mix(i, 2);   // dials
      for (i = 2; i <= 4; i = i + 1) mix(i, 8);    // neighbours
      if (h === 64'hE435D91D6D92A1D8)
         $display("TB_CANARY PASS: 0x%016h", h);
      else
         $display("TB_CANARY FAIL: 0x%016h", h);
      $finish;
   end
endmodule
