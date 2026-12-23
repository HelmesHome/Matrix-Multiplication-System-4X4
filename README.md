# 4x4 Matrix Multiplication System (Verilog HDL)

A hierarchical RTL hardware accelerator for **4x4 signed matrix multiplication** ($C = A \times B$), developed in **Verilog HDL** using **Xilinx Vivado 2024.2** for the **Logic Design with HDL (HK242)** course at Ho Chi Minh City University of Technology (HCMUT) — Faculty of Computer Science and Engineering.

* **Target FPGA:** Xilinx Zynq-7000 (`xc7z020clg400-1`) — Digilent Arty Z7-20
* **Design Methodology:** Bottom-up hierarchical structural Verilog + synchronous FSM control

---

## 1. System Specification

The system computes the product of two $4 \times 4$ matrices ($A$ and $B$) and outputs the resulting $4 \times 4$ matrix ($C$):

$$C[i][j] = \sum_{k=0}^{3} A[i][k] \cdot B[k][j] \quad (0 \le i, j \le 3)$$

### Port Interface (`matrix_mult`)

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1-bit | System clock (rising-edge triggered) |
| `rst` | Input | 1-bit | Synchronous active-high reset |
| `wrt_en` | Input | 1-bit | Write enable signal to trigger the sequential input loading process |
| `din` | Input | 8-bit (`[7:0]`) | Sequential signed integer input (32 values total: first 16 for Matrix $A$, next 16 for Matrix $B$; MSB is sign bit) |
| `dout` | Output | 17-bit (`[16:0]`) | Sequential signed integer output (16 values of Matrix $C$; MSB is sign bit) |

---

## 2. Hardware Architecture & Operation

### Datapath Hierarchy
Instead of relying on behavioral `*` operators, the multiplication datapath is built structurally from gate-level primitives and instantiated **4 times in parallel** to compute a full dot product per output cycle:

```text
matrix_mult (4x4MatrixMulti.v)         # Top-level FSM & 4-way parallel dot-product engine
 └── wallace8x8 (wallace8x8.v) x4      # 8x8 signed multiplier (Carry-Save Array)
      ├── and_array (and_array.v)      # Partial product generation with sign handling
      ├── adder_array (adder_array.v)  # Carry-save reduction stages
      │    ├── HA (HA.v)               # Gate-level Half Adder
      │    └── FA (FA.v)               # Gate-level Full Adder
      └── FA (FA.v)                    # Final ripple-carry addition stage
```

### Finite State Machine (FSM)

```mermaid
stateDiagram-v2
    [*] --> IDLE : rst = 1
    IDLE --> IDLE : wrt_en = 0
    IDLE --> LOADING : wrt_en = 1\n(load_counter = 0)
    LOADING --> LOADING : load_counter < 31\n(load A, B)
    LOADING --> WAIT : load_counter == 31
    WAIT --> OUTPUTTING : 1 cycle\n(output_counter = 0)
    OUTPUTTING --> OUTPUTTING : output_counter < 15\n(dout = sum)
    OUTPUTTING --> IDLE : output_counter == 15
```

1. **`IDLE` (`2'b00`)** — Waits for `wrt_en == 1`. Resets `load_counter` to `0` and transitions to `LOADING`.
2. **`LOADING` (`2'b01`)** — Captures `din` sequentially on each rising clock edge while `wrt_en` is asserted:
   * Cycles `0–15`: Stored in internal register bank `A[0:15]` (row-major order).
   * Cycles `16–31`: Stored in internal register bank `B[0:15]` (row-major order).  
   Transitions to `WAIT` once `load_counter == 31`.
3. **`WAIT` (`2'b11`)** — Inserts a 1-cycle settling period after loading completes, resets `output_counter` to `0`, and transitions to `OUTPUTTING`.
4. **`OUTPUTTING` (`2'b10`)** — Decodes row and column indices (`i = output_counter[3:2]`, `j = output_counter[1:0]`), feeds the corresponding row of $A$ and column of $B$ into the 4 parallel `wallace8x8` units, sums the four 16-bit products (`prod0`–`prod3`), and streams `dout` at **1 element per clock cycle** for 16 cycles before returning to `IDLE`.

---

## 3. Repository Structure

```text
Matrix-Multiplication-System-4X4/
├── .gitignore                               # Ignores Vivado build, cache, and simulation artifacts
├── README.md                                # Project documentation
├── Wallace8x8_major_assignment.xpr          # Xilinx Vivado 2024.2 project file
└── Wallace8x8_major_assignment.srcs/
    ├── sources_1/new/
    │   ├── 4x4MatrixMulti.v                 # Top-level module (matrix_mult) & 4-state FSM
    │   ├── wallace8x8.v                     # Structural 8x8 signed multiplier
    │   ├── and_array.v                      # Partial product generator
    │   ├── adder_array.v                    # Carry-save adder array stage
    │   ├── FA.v                             # Gate-level Full Adder
    │   ├── HA.v                             # Gate-level Half Adder
    │   ├── FAd.v                            # Alternative MUX-based Full Adder (disabled)
    │   └── MUX.v                            # 2-to-1 Multiplexer (disabled)
    └── sim_1/new/
        ├── test.v                           # Top-level testbench (matrix_mult_tb)
        └── tb.v                             # Standalone multiplier testbench (disabled)
```

---

## 4. How to Run Simulation (Xilinx Vivado)

1. Clone this repository and open `Wallace8x8_major_assignment.xpr` in **Xilinx Vivado 2024.2** (or newer).
2. Confirm that:
   * **Design Sources Top Module:** `matrix_mult` (`4x4MatrixMulti.v`)
   * **Simulation Sources Top Module:** `matrix_mult_tb` (`test.v`)
3. In the **Flow Navigator**, select **Simulation → Run Behavioral Simulation** to verify input loading (`din`), state transitions, and output streaming (`dout`).

---

## 5. Notes
* The assignment specification defines `dout` as 17-bit signed (`[16:0]`). In two's-complement arithmetic, the extreme boundary case where all 4 products equal $(-128) \times (-128)$ sums to $+65536$, which exceeds the 17-bit signed maximum ($+65535$) and would require 18-bit width (`[17:0]`) to avoid overflow.