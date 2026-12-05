# 4:1 Multiplexer: My First RTL to GDSII Project

This is my first complete RTL-to-GDSII flow. I designed a 4:1 multiplexer in Verilog, verified it with a testbench, and took it through synthesis, floorplanning, placement, routing, signoff checks (DRC and LVS) and GDSII generation. I used **OpenLane 2** and the open-source **SkyWater SKY130** PDK, running everything on Google Colab from a Windows laptop.

## Design
- Function: `y` = `a`, `b`, `c` or `d`, selected by `sel[1:0]`
- Purely combinational (no clock)
- RTL: [`src/mux4to1.v`](src/mux4to1.v)
- Testbench: [`src/tb_mux4to1.v`](src/tb_mux4to1.v) (all 4 select values, with two input patterns)

## Final layout
The routed 60 x 60 µm die, as written to GDSII:

![Final layout](mux4to1_layout.png)

## Standard cell
A layer-by-layer view of the SKY130 `sky130_fd_sc_hd__mux4_1` standard cell (li1, met1, poly, diff, nwell, contacts). It is the 4:1 mux cell that implements this function.

![mux4_1 cell](mux4_1_cell%20%281%29.png)

> Note: this picture shows `mux4_1`. Yosys picked the `mux4_2` variant (same function, stronger output drive) for my run, as shown in the synthesis report. The internal structure is the same.

## Steps I followed
1. **Set up the environment.** My laptop runs Windows, so I used Google Colab (a temporary Ubuntu VM). I created a notebook called `4to1_MUX_RTL_to_GDS`.
2. **Installed the tools.** I installed Nix, then OpenLane 2, which pulls in Yosys, OpenROAD, Magic, KLayout and Netgen. The SKY130 PDK is fetched when OpenLane first runs.
3. **Created the project folder** `mux_project` with `src/` for the RTL.
4. **Wrote the RTL** in `src/mux4to1.v`, a 4:1 mux using a conditional (`?:`) assign on `sel`.
5. **Wrote a testbench** in `src/tb_mux4to1.v`. It checks all four select values for two input patterns and prints PASS or FAIL for each.
6. **Simulated the RTL** with Icarus Verilog (`iverilog` and `vvp`) and confirmed `ALL TESTS PASSED`.
7. **Wrote `config.json`** for OpenLane (design name, source file, no clock, 60 x 60 µm die, 50% placement density).
8. **Ran the flow** with `openlane config.json`. OpenLane runs these stages automatically:
   - Yosys synthesis (RTL to gate-level netlist)
   - OpenROAD floorplan, I/O placement, power grid, global and detailed placement
   - Routing and parasitic (SPEF) extraction
   - Static timing analysis across the SKY130 corners
   - Magic and KLayout for DRC and GDS generation, Netgen for LVS
9. **Checked the results** in `runs/<timestamp>/final/` (see the table below).
10. **Viewed the layout** from the final GDS and saved the screenshots.
11. **Backed up the project.** The Google Drive mount failed in Colab with a credential error, so I downloaded the project as a zip to my laptop, since Colab VMs are temporary.
12. **Published it on GitHub** with the RTL, testbench, config, layout images and the full OpenLane run folder.

## Results
| Metric | Value |
|---|---|
| Synthesized logic | 1 x `sky130_fd_sc_hd__mux4_2` (22.52 µm²) |
| Die size | 60 x 60 µm |
| Total instances (incl. tap cells and buffers) | 32 |
| Routed wirelength | 182 µm |
| Total power | about 3.78 µW |
| Worst setup slack | 3.78 ns |
| Worst hold slack | 4.09 ns |
| Magic DRC errors | 0 |
| KLayout DRC errors | 0 |
| LVS errors | 0 |
| Antenna violations | 0 |

Source: [`runs/RUN_2026-12-05_07-05-33/final/metrics.json`](runs/RUN_2026-12-05_07-05-33/final/metrics.json). The design has no clock, so the timing numbers come from OpenLane's default constraints.

## How to reproduce
```bash
# 1. Simulate
iverilog -o sim src/tb_mux4to1.v src/mux4to1.v && vvp sim

# 2. Run the RTL-to-GDS flow (OpenLane 2)
openlane config.json
```
Outputs appear in `runs/<timestamp>/final/` (`gds/`, `lef/`, `nl/`, `metrics.json`, ...). My final GDS is at [`runs/RUN_2026-12-05_07-05-33/final/gds/mux4to1.gds`](runs/RUN_2026-12-05_07-05-33/final/gds/mux4to1.gds).

## Repo layout
```
src/                         RTL (mux4to1.v) and testbench (tb_mux4to1.v)
config.json                  OpenLane configuration
runs/RUN_2026-12-05_07-05-33/
    final/                   final outputs: gds/, lef/, def/, nl/, metrics.json, ...
mux4to1_layout.png           final layout screenshot
mux4_1_cell (1).png          standard cell screenshot
```

## Tools
OpenLane 2 · Yosys · OpenROAD · Magic · KLayout · Netgen · SKY130 PDK · Icarus Verilog · Google Colab

## What I learned
- The full RTL-to-GDSII flow end to end, from Verilog to a DRC- and LVS-clean layout
- How to read synthesis, timing, DRC and LVS reports
- How a `config.json` controls die size and placement density

## Next
Full adder RTL-to-GDS.
