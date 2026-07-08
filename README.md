# Vending Machine - Mealy Finite State Machine

A complete hardware implementation of a **Vending Machine** using **Mealy Finite State Machine (FSM)** in Verilog HDL. This project demonstrates state machine design, combinational logic, and hardware description language principles.

---

## 📋 Project Overview

This project implements a vending machine controller that manages cash collection, item selection, validation, change dispensing, and error handling. The design uses a **Mealy FSM** where outputs depend on both current state and inputs.

**Status:** ✅ Complete & Simulated

---

## 🎯 Key Features

### **Core Functionality:**
- ✅ **Cash Collection** - Accept user cash input
- ✅ **Item Selection** - Allow user to select items
- ✅ **Price Validation** - Check if cash is sufficient
- ✅ **Change Calculation** - Calculate and dispense change
- ✅ **Item Availability Check** - Verify item stock
- ✅ **Error Handling** - Handle insufficient funds and unavailable items
- ✅ **Transaction Cancellation** - Allow users to cancel and get cash back

---

## 📊 State Machine Design

### **States (5 Total):**

| State | Code | Description |
|-------|------|-------------|
| **READY** | `000` | Initial state, waiting for cash input |
| **CASH_COLLECTED** | `001` | Cash received, waiting for item selection |
| **DISPENSE_CHANGE** | `010` | Calculate and dispense change |
| **DISPENSE_ITEM** | `011` | Dispense the selected item |
| **TRANSACTION_CANCELLED** | `100` | Transaction cancelled, return cash |

---

## 🔄 State Transition Diagram

```
        ┌─────────────┐
        │    READY    │
        │   (000)     │
        └──────┬──────┘
               │
         insert_cash > 0
               │
               ▼
        ┌─────────────────────┐
        │ CASH_COLLECTED      │
        │     (001)           │
        └──────┬──────────────┘
               │
        ┌──────┴──────────────────┬────────────────┐
        │                         │                │
   select_item          cancel           !item_available
   item_available                                  │
        │                         │                │
        ▼                         │                ▼
   ┌─────────────┐              │         ┌──────────────────┐
   │ Check Price │              │         │ TRANSACTION_     │
   │             │              │         │ CANCELLED (100)  │
   └──┬────────┬─┘              │         └─────────┬────────┘
      │        │                │                   │
      │ cash>price              │           dispensed_change
      │ cash==price             │           = insert_cash
      │ cash<price              │                   │
      │        │                │                   ▼
      ▼        ▼                ▼           ┌─────────────┐
   ┌─────────────────┐   ┌─────────────┐   │    READY    │
   │DISPENSE_CHANGE │   │DISPENSE_ITEM│   │   (000)     │
   │     (010)       │   │    (011)    │   └─────────────┘
   └────────┬────────┘   └────────┬────┘
            │                     │
     dispensed_change       dispensed_item
     = cash - price        = 8'b1
            │                     │
            └──────────┬──────────┘
                       ▼
              ┌─────────────────┐
              │ DISPENSE_ITEM   │
              │     (011)       │
              └────────┬────────┘
                       │
                       ▼
              ┌─────────────┐
              │    READY    │
              │   (000)     │
              └─────────────┘
```

---

## 🔌 Port Specifications

### **Inputs:**

| Port | Width | Description |
|------|-------|-------------|
| `clk` | 1-bit | Clock signal for state synchronization |
| `reset` | 1-bit | Asynchronous reset signal |
| `insert_cash[7:0]` | 8-bit | Cash amount inserted by user (0-255) |
| `item_price[7:0]` | 8-bit | Price of selected item (0-255) |
| `item_available` | 1-bit | Item availability flag (1=available, 0=unavailable) |
| `select_item` | 1-bit | Item selection trigger |
| `cancel` | 1-bit | Transaction cancellation trigger |

### **Outputs:**

| Port | Width | Description |
|------|-------|-------------|
| `dispensed_item[7:0]` | 8-bit | Dispensed item value/ID |
| `dispensed_change[7:0]` | 8-bit | Change amount to dispense |
| `error` | 1-bit | Error flag (1=error, 0=no error) |

---

## 🛠 Implementation Details

### **FSM Type:** Mealy Machine
- Outputs depend on **current state AND inputs**
- Outputs change asynchronously based on input changes
- More responsive than Moore FSM

### **Reset Behavior:**
- Asynchronous reset on `posedge reset`
- Resets all outputs to default values
- Returns to `READY` state

### **Clock Sensitivity:**
- State updates on `posedge clk`
- Synchronous state transitions
- Prevents metastability issues

---

## 📝 Operational Flow

```
1. READY STATE
   └─ Wait for cash input
   
2. CASH_COLLECTED STATE
   ├─ Wait for item selection
   ├─ Check item availability
   └─ Check if cancel requested
   
3. PRICE VALIDATION
   ├─ IF (cash > price) → DISPENSE_CHANGE
   ├─ IF (cash == price) → DISPENSE_ITEM
   └─ IF (cash < price) → ERROR + TRANSACTION_CANCELLED
   
4. CHANGE DISPENSING
   └─ Calculate change = cash - price
   └─ Dispense change → DISPENSE_ITEM
   
5. ITEM DISPENSING
   └─ Dispense item
   └─ Return to READY
   
6. CANCELLATION
   └─ Return all cash
   └─ Return to READY
```

---

## 💡 Design Features

### **Error Handling:**
- ✅ Insufficient cash detection
- ✅ Unavailable item detection
- ✅ Invalid transaction prevention
- ✅ Error flag output

### **User-Friendly:**
- ✅ Transaction cancellation support
- ✅ Change calculation and dispensing
- ✅ Clear state progression
- ✅ Error notifications via $display

### **Synthesizable:**
- ✅ Standard Verilog syntax
- ✅ Compatible with FPGA tools
- ✅ Synthesizable FSM structure
- ✅ No blocking statements in combinational logic

---

## 📂 File Structure

```
Vending_Machine_minor_Btech_project/
│
├── vending_machine_mealy.v        - Main FSM module
├── vending_machine_tb.v           - Testbench (optional)
├── simulation_results/            - Waveform outputs
├── constraints/                   - FPGA constraints (if applicable)
├── docs/                          - Additional documentation
└── README.md                      - This file
```

---

## 🧪 Testing & Simulation

### **Test Scenarios:**

1. **Normal Purchase (Exact Change):**
   ```
   insert_cash = 50
   item_price = 50
   → CASH_COLLECTED → DISPENSE_ITEM → READY
   ```

2. **Purchase with Change:**
   ```
   insert_cash = 100
   item_price = 50
   → CASH_COLLECTED → DISPENSE_CHANGE → DISPENSE_ITEM → READY
   change = 50
   ```

3. **Insufficient Funds:**
   ```
   insert_cash = 30
   item_price = 50
   → CASH_COLLECTED → ERROR → TRANSACTION_CANCELLED → READY
   error = 1
   ```

4. **Item Unavailable:**
   ```
   item_available = 0
   → CASH_COLLECTED → ERROR → TRANSACTION_CANCELLED → READY
   error = 1
   ```

5. **User Cancellation:**
   ```
   cancel = 1
   → CASH_COLLECTED → TRANSACTION_CANCELLED → READY
   dispensed_change = insert_cash
   ```

---

## 🚀 How to Use

### **Simulation (ModelSim/Vivado):**

1. Create new project in Vivado/ModelSim
2. Add `vending_machine_mealy.v` as source file
3. Add testbench file (if provided)
4. Run simulation
5. View waveforms to verify state transitions

### **Synthesis (FPGA):**

1. Create Vivado project
2. Add constraint file (`.xdc`)
3. Add source file
4. Run synthesis
5. Run implementation
6. Generate bitstream
7. Program FPGA board

---

## 📊 Example Waveform Output

```
Time:   0ns      100ns    200ns    300ns    400ns
State:  READY → CASH_C → CHECK → DISP_CH → DISP_ITEM → READY
Cash:   ──────── 100 ────────────────────────────────
Price:  ──────────── 50 ─────────────────────────────
Change: ──────────────────────── 50 ─────────────────
Item:   ─────────────────────────────────── 1 ───────
Error:  ──────────────────────────────────────────────
```

---

## 🔍 Key Code Sections

### **Sequential Logic (State Update):**
```verilog
always @(posedge clk or posedge reset) begin
    if (reset) begin
        // Reset outputs and state
        current_state <= READY;
    end
    else
        current_state <= next_state;  // Update state
end
```

### **Combinational Logic (State Transitions & Outputs):**
```verilog
always @(insert_cash or item_price or ...) begin
    case (current_state)
        READY: ...
        CASH_COLLECTED: ...
        // ... other states
    endcase
end
```

---

## 📚 Learning Outcomes

This project demonstrates:

✅ **Finite State Machine Design** - 5-state system
✅ **Mealy vs Moore FSMs** - Output dependencies
✅ **Verilog Syntax** - Module design, always blocks
✅ **Combinational Logic** - Decision making
✅ **Sequential Logic** - State management
✅ **Error Handling** - Exception cases
✅ **Hardware Simulation** - Verification
✅ **FPGA Design Flow** - Complete workflow

---

## 🎓 Course Information

- **Subject:** Digital Electronics / VLSI Design
- **Project Type:** B.Tech Minor Project
- **Difficulty:** Intermediate
- **Estimated Time:** 20-30 hours
- **Tools:** Verilog, Vivado/ModelSim, FPGA

---

## 📖 References

- IEEE Standard 1364-2005: Verilog Hardware Description Language
- FPGA Design using Vivado
- Finite State Machine Design Principles
- Digital Logic and Computer Design

---

## 🤝 Author

**Nimmalasreepraneeth**
- GitHub: [@Nimmalasreepraneeth](https://github.com/Nimmalasreepraneeth)
- Project: [Vending Machine](https://github.com/Nimmalasreepraneeth/Vending_Machine_minor_Btech_project)

---

## 📝 Notes

- This is a **Mealy FSM** implementation
- Outputs are **combinational** and respond immediately to input changes
- State transitions occur on **positive clock edge**
- Reset is **asynchronous** for reliability
- All outputs reset on power-up or reset signal

---

## ⭐ Highlights

- ✅ **Complete FSM Implementation** - All 5 states implemented
- ✅ **Realistic Vending Logic** - Accurate transaction handling
- ✅ **Error Detection** - Comprehensive error checking
- ✅ **Well-Documented** - Clear code comments
- ✅ **Synthesizable** - Ready for FPGA deployment
- ✅ **Professional Design** - Industry best practices

---

*Project Status: ✅ Complete*

*Last Updated: July 2026*

*For questions or improvements, feel free to contact or create an issue!*
