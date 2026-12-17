# FSM Diagram

The **FSM Diagram** (Finite State Machine) lets you model deterministic and nondeterministic automata with initial, regular, and final states, test input strings in an interactive simulator, and exchange models in GraphML format.

![FSM Diagram Decimal example](../images/notation-fsm.png)

## Palette, Properties, and Quick-Create Adornments

| Palette Tool | Use | Key Properties |
| --- | --- | --- |
| **Initial state** | Starting point marker (solid black circle) pointing into the first state. | Connects to the starting state via a **Transition**. |
| **State** | Regular automaton state (single circle). | **Name**, **Final** checkbox (toggles accepting double-circle border). |
| **Final state** | Accepting state (double circle). | **Name**, **Final** checkbox. |
| **Transition** | Directed arrow between states (including self-loops). | **Name** (input symbol such as `0`, `1`, or comma-separated symbols like `a,b`). |

**Quick-create adornments:** Select any state to show small icon buttons beside it for quickly adding a connected transition or another state.

## Notation-Specific Tools and Workflows

- **Interactive Simulator:**
  - Click **Model → Open Simulator** to open the **Finite State Machine Simulator**.
  - Enter an input sequence in **Input:** (use **Separated by:** for multi-character tokens; default `,`), then click **Start**.
  - Step through recognition with **Next**, **Back**, **Run**, **Stop**, and **Reset**. Active states and transitions highlight live on the diagram, and the terminal bar shows which tokens have been consumed.
- **GraphML Export and Import:**
  - Click **Model → Export as GraphML...** to save the automaton to a `.graphml` (or `.xml`) file.
  - Click **Model → Import from GraphML...** to import an FSM from GraphML into the active editor; OpenPonk refreshes the **Project Tree**, displays all imported elements, and applies the default layout.

For general editing, layouts, and PNG/SVG/PDF export, see [Working with Diagrams](../working-with-diagrams.md) and [Saving and Exporting](../saving-and-exporting.md).

## Built-In Examples

Open an example directly inside OpenPonk, or select **FSM Diagram** under **Quick Start** in **OpenPonk Project Browser**:

- [Open Divisibility](openponk://template/OPFsmPlugin/Divisibility) — Recognizes binary numbers divisible by 3 (`%3=0`, `%3=1`, `%3=2`).
- [Open Decimal](openponk://template/OPFsmPlugin/Decimal) — Recognizes signed decimal numbers with optional fractional digits.
