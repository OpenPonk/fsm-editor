# FSM Diagram

The **FSM Diagram** (Finite State Machine) lets you model deterministic and nondeterministic automata with initial, regular, and final states, test input strings in an interactive simulator, and exchange models in GraphML format.

![FSM Diagram Decimal example](../images/notation-fsm.png)

## Palette, Properties, and Quick-Create Adornments

| Palette Tool | Use | Key Properties |
| --- | --- | --- |
| **Initial state** | Starting point marker (solid black circle) pointing into the first state. | Connects to the starting state via a **Transition**. |
| **State** | Regular automaton state (single circle). | **Name** (supports multiline labels), **Final** checkbox (toggles accepting double-circle border). |
| **Final state** | Accepting state (double circle). | **Name** (supports multiline labels), **Final** checkbox. |
| **Transition** | Directed arrow between states (including self-loops). | **Name** (input symbol such as `0`, `1`, or comma-separated symbols like `a,b`), **Match Regex** (optional regular expression such as `^[0-9]$`; when set, overrides **Name** during simulation). |

**Quick-create adornments:** Select any state to show small icon buttons beside it for quickly adding a connected transition or another state.

## Notation-Specific Tools and Workflows

- **Interactive Simulator:**
  - Click **Model → Open Simulator** to open the **FSM Simulation** window for the active diagram (re-clicking activates the existing simulator window, and closing the diagram editor closes the simulator automatically).
  - Enter an input sequence in **Input:** (leave empty to test the empty string `ε`, or use **Separated by:** for multi-character tokens; default `,`), choose a playback **Step delay:** (`0.1 s` to `5 s`), and click **Start**.
  - Step through recognition with **Next**, **Back**, **Play** / **Pause**, **Reset** (restarts from the initial state), and **Stop** (ends the run, clears highlights, and unlocks input editing). Active states and transitions highlight live on the diagram, and the terminal bar shows which tokens have been consumed.
  - Editing or undoing changes to the FSM while a run is started pauses playback, clears highlights, and shows a **Model changed** banner with a **Restart** button until you click **Restart** or **Stop** (layout and style changes do not interrupt the run).
- **GraphML Export and Import:**
  - Click **Model → Export as GraphML...** to save the automaton to a `.graphml` (or `.xml`) file.
  - Click **Model → Import from GraphML...** to import an FSM from GraphML into the active editor; OpenPonk refreshes the **Project Tree**, displays all imported elements, and applies the default layout.

For general editing, layouts, and PNG/SVG/PDF export, see [Working with Diagrams](../working-with-diagrams.md) and [Saving and Exporting](../saving-and-exporting.md).

## Built-In Examples

Open an example directly inside OpenPonk, or select **FSM Diagram** under **Quick Start** in **OpenPonk Project Browser**:

- [Open Divisibility](openponk://template/OPFsmPlugin/Divisibility) — Recognizes binary numbers divisible by 3 (`%3=0`, `%3=1`, `%3=2`).
- [Open Decimal](openponk://template/OPFsmPlugin/Decimal) — Recognizes signed decimal numbers with optional fractional digits.
