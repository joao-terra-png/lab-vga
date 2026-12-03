module mem (
  input  logic        clk,
  input  logic [3:0]  wmask,   // MUDOU: antes era "we" (1 bit); agora 1 bit por byte
  input  logic [31:0] a, wd,
  output logic [31:0] rd,
  input  logic [31:0] va,
  output logic [31:0] vd);

  logic [3:0][7:0] RAM [0:255]; // MUDOU: cada palavra = 4 bytes separados

  // initialize memory with instructions and data
  initial
    $readmemh("riscv.hex", RAM);

  // regular port (read/write): grava so os bytes marcados na mascara
  always_ff @(posedge clk)
  begin
    if (wmask[0]) RAM[a[31:2]][0] <= wd[ 7: 0];
    if (wmask[1]) RAM[a[31:2]][1] <= wd[15: 8];
    if (wmask[2]) RAM[a[31:2]][2] <= wd[23:16];
    if (wmask[3]) RAM[a[31:2]][3] <= wd[31:24];
    rd <= RAM[a[31:2]];
  end

  // video port (read only)
  always_ff @(posedge clk)
    vd <= RAM[va[31:2]];
endmodule
