`default_nettype none

module tt_um_ita_upa_morse (
    input  wire [7:0] ui_in,    // ui_in[0] = turbo (para simulación)
    output wire [7:0] uo_out,   // [6:0] = segmentos a..g, [7] = punto = Morse
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,  // [0] = LED ITA, [1] = LED UPA
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    // 1) Reloj lento: una "unidad" de Morse (~200 ms con reloj de 1 MHz)
    reg [17:0] pre;
    wire [17:0] limite = ui_in[0] ? 18'd3 : 18'd199999;
    wire tick = (pre == limite);

    always @(posedge clk) begin
        if (!rst_n)    pre <= 18'd0;
        else if (tick) pre <= 18'd0;
        else           pre <= pre + 18'd1;
    end
// 2) Mensaje "ITA UPA" en Morse: 1 = encendido, 0 = apagado, 1 bit por unidad
    //    I=.. T=- A=.-  (espacio)  U=..- P=.--. A=.-  (espacio)
    wire [59:0] msg = {
        6'b101000,          // I
        6'b111000,          // T
        12'b101110000000,   // A + espacio entre palabras
        10'b1010111000,     // U
        14'b10111011101000, // P
        12'b101110000000    // A + espacio entre palabras
    };

    // 3) Posición actual dentro del mensaje (0 a 59)
    reg [5:0] idx;
    always @(posedge clk) begin
        if (!rst_n)    idx <= 6'd0;
        else if (tick) idx <= (idx == 6'd59) ? 6'd0 : idx + 6'd1;
    end

    wire morse = msg[6'd59 - idx];

    // 4) Qué letra mostrar según la posición
    reg [6:0] seg;   // bit0 = a ... bit6 = g
    always @(*) begin
        if      (idx < 6'd6)  seg = 7'b0110000; // I
        else if (idx < 6'd12) seg = 7'b1111000; // t
        else if (idx < 6'd24) seg = 7'b1110111; // A
        else if (idx < 6'd34) seg = 7'b0111110; // U
        else if (idx < 6'd48) seg = 7'b1110011; // P
        else                  seg = 7'b1110111; // A
    end

    wire turno_ita = (idx < 6'd24);

    // 5) Salidas
    assign uo_out  = {morse, seg};
    assign uio_out = {6'b0, ~turno_ita, turno_ita};
    assign uio_oe  = 8'b00000011;   // solo uio[1:0] son salidas

    wire _unused = &{ena, ui_in[7:1], uio_in, 1'b0};

endmodule
