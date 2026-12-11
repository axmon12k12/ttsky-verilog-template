`timescale 1ns / 1ps

module tb;

  reg        clk    = 0;
  reg        rst_n  = 0;
  reg        ena    = 1;
  reg  [7:0] ui_in  = 8'b0000_0001;   // bit 0 = TURBO (obligatorio al simular)
  reg  [7:0] uio_in = 8'b0;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

  tt_um_ita_upa_morse dut (
    .ui_in  (ui_in),
    .uo_out (uo_out),
    .uio_in (uio_in),
    .uio_out(uio_out),
    .uio_oe (uio_oe),
    .ena    (ena),
    .clk    (clk),
    .rst_n  (rst_n)
  );
// Reloj de 100 MHz en la simulación (periodo de 10 ns)
  always #5 clk = ~clk;

  // Archivo de ondas para EPWave
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
  end

  // Reset y duración: 2 mensajes completos (cada uno son 60 unidades x 4 ciclos)
  initial begin
    #52 rst_n = 1;
    #5000;
    if (uio_oe !== 8'b0000_0011) $display("ERROR: uio_oe incorrecto");
    $display("\nFin de la simulacion");
    $finish;
  end

  // Decodificador de Morse: lee el punto decimal una vez por unidad
  integer on_run  = 0;
  integer off_run = 0;

  always @(posedge clk) begin
    if (rst_n && dut.tick) begin
      if (uo_out[7]) begin
        if      (off_run == 3) $write(" ");      // espacio entre letras
        else if (off_run == 7) $write("   ");    // espacio entre palabras
        off_run = 0;
        on_run  = on_run + 1;
      end else begin
        if      (on_run == 1) $write(".");
        else if (on_run == 3) $write("-");
        on_run  = 0;
        off_run = off_run + 1;
      end
    end
  end

  // Dice qué letra se muestra en el display cada vez que cambia
  always @(uo_out[6:0]) begin
    if (rst_n) begin
      case (uo_out[6:0])
        7'b0110000: $display("\n[%0t ns] Display: I   LED_ITA=%b LED_UPA=%b", $time, uio_out[0], uio_out[1]);
        7'b1111000: $display("\n[%0t ns] Display: t   LED_ITA=%b LED_UPA=%b", $time, uio_out[0], uio_out[1]);
        7'b1110111: $display("\n[%0t ns] Display: A   LED_ITA=%b LED_UPA=%b", $time, uio_out[0], uio_out[1]);
        7'b0111110: $display("\n[%0t ns] Display: U   LED_ITA=%b LED_UPA=%b", $time, uio_out[0], uio_out[1]);
        7'b1110011: $display("\n[%0t ns] Display: P   LED_ITA=%b LED_UPA=%b", $time, uio_out[0], uio_out[1]);
        default:    ;
      endcase
    end
  end

endmodule
