# Differential Filter on RAM

A synchronous VHDL hardware module that applies a configurable differential filter to signed 8-bit samples stored in RAM. Developed as a two-person final Digital Logic Design project at Politecnico di Milano in 2024–2025.

## Architecture

- Finite-state machine for control, memory addressing and the start/done handshake.
- Two selectable filter configurations (order 3 or 5), with coefficients loaded from RAM.
- Seven-sample sliding window with zero padding at the boundaries.
- Signed multiply–accumulate datapath with a 19-bit accumulator.
- Shift-and-add approximation of normalisation by 12 or 60, including correction for negative results.
- Saturation to the signed 8-bit range (−128 to 127) and write-back to RAM.

```mermaid
flowchart LR
    A["RAM: header and input samples"] --> B["Address generation / coefficient loading"]
    B --> C["Seven-sample window"]
    C --> D["Multiply and accumulate"]
    D --> E["Shift-add normalisation"]
    E --> F["8-bit saturation"]
    F --> G["RAM: filtered samples"]
    H["Finite-state machine"] -. control .-> B
    H -. control .-> C
    H -. control .-> G
```

## Hardware interface

| Signal | Direction | Purpose |
| --- | --- | --- |
| `i_clk` | Input | Clock |
| `i_rst` | Input | Active-high reset |
| `i_start` | Input | Start processing |
| `i_add` | Input | 16-bit base address |
| `i_mem_data` | Input | 8-bit memory data |
| `o_mem_addr` | Output | 16-bit memory address |
| `o_mem_data` | Output | 8-bit memory write data |
| `o_mem_en` | Output | Memory enable |
| `o_mem_we` | Output | Memory write enable |
| `o_done` | Output | Processing complete |

## Original verification results

The following measurements are documented in the original project report; they have not been independently reproduced for this repository.

| Metric | Reported result |
| --- | --- |
| FPGA target | Xilinx Artix-7 (7a200t-fbg484-1) |
| Worst negative slack (WNS) | +5.492 ns |
| Total negative slack (TNS) | 0 ns |
| Worst hold slack (WHS) | +0.134 ns |
| Worst pulse width slack (WPWS) | +9.500 ns |
| LUT and flip-flop utilisation | Below 1% each |

The team performed behavioural and post-synthesis functional simulations, including boundary cases, saturation and repeated resets. The original testbenches and Vivado project files are not included in this repository.

## Using the module

The RTL source is available at [src/project_reti_logiche.vhd](src/project_reti_logiche.vhd).

Import it into a Vivado RTL project, set `project_reti_logiche` as the top-level entity, and provide a compatible external RAM model, testbench and timing constraints to reproduce the original verification flow. The source is not a standalone executable.

## Academic context

- **University:** Politecnico di Milano
- **Course:** Digital Logic Design (Progetto di Reti Logiche)
- **Degree:** BSc in Computer Engineering
- **Academic year:** 2024–2025
- **Team:** Lorenzo Bona and Matteo Botti
- **My project grade:** 28/30

The original VHDL logic is preserved; the source was extracted from an RTF backup and reformatted, with its original Italian comments omitted. The course specification and internal report are not redistributed. No open-source licence has been granted for this portfolio copy.
