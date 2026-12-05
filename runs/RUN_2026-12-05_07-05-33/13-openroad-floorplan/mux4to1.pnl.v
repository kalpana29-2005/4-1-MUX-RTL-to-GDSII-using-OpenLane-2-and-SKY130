module mux4to1 (a,
    b,
    c,
    d,
    y,
    sel);
 input a;
 input b;
 input c;
 input d;
 output y;
 input [1:0] sel;

 wire VPWR;
 wire VGND;

 sky130_fd_sc_hd__mux4_2 _0_ (.A0(a),
    .A1(b),
    .A2(c),
    .A3(d),
    .S0(sel[0]),
    .S1(sel[1]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(y));
endmodule
