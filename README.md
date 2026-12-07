# EV Powertrain Modeling and Control

**Design, simulation and control of an electrified vehicle power conversion system using MATLAB and Simulink.**

Academic team project | Electrical Technologies for eMobility (01TVEQW) | Politecnico di Torino | Group 7

![MATLAB](https://img.shields.io/badge/MATLAB-R2025b-0076A8) ![Simulink](https://img.shields.io/badge/Simulink-System%20Simulation-E87522)

## Overview

This project investigates the sizing, modeling and control of an xEV traction power conversion chain: a high-voltage battery, a bidirectional DC-DC boost converter, a three-phase inverter and a synchronous electric motor. Three self-contained Simulink models allow the converter, motor drive and integrated powertrain to be studied separately.

![Powertrain architecture](docs/images/powertrain-architecture.png)

## Engineering approach

- **Power electronics:** input inductor sizing, semiconductor voltage/current stress analysis, and averaged versus switched converter models.
- **Cascaded control:** inner current and outer DC-link voltage PI loops, designed using frequency-domain analysis.
- **Electric motor modeling:** identification of machine parameters from supplied flux maps, including cross-saturation-aware inverse lookup tables (LUTs).
- **Field-oriented control (FOC):** current regulation, maximum torque per ampere (MTPA), maximum torque per volt (MTPV) trajectory analysis and flux-weakening operation.
- **System integration:** coupled converter and inverter average models, DC-link startup and torque tracking.

## Results

The following design parameters and simulation results are reported in the [project report](docs/project-report.pdf); they are not independently reproduced benchmarks or hardware measurements.

| Parameter or result | Value |
| --- | ---: |
| Rated DC-DC converter output power | 5 kW |
| Battery voltage | 500 V |
| DC-link reference | 800 V |
| Converter switching frequency | 35 kHz |
| Reported switched-model DC-link ripple at rated load | approx. 0.25 V |
| Full-system DC-link ramp | 50 ms |
| Maximum torque reference | 12.84 Nm |
| Residual torque error with corrected inverse LUTs | below 0.1% |

### DC-DC converter

The cascaded PI controller regulates the DC-link voltage during startup and load insertion. The switched model additionally captures switching ripple. The report gives inner and outer loop phase margins of 45° and 63°, respectively.

![Inner current loop Bode plot](docs/images/converter-inner-loop-bode.png)

![DC-link voltage ripple](docs/images/dc-link-voltage-ripple.png)

### Motor drive and field-oriented control

The standalone drive is evaluated using a below-base-speed torque ramp and a separate flux-weakening operating point. The MTPA/MTPV trajectories are derived from the supplied machine data; the documented flux-weakening test uses manually imposed current references rather than an automatic MTPV controller.

![MTPA and MTPV trajectories](docs/images/mtpa-mtpv-trajectories.png)

![FOC current tracking](docs/images/foc-current-tracking.png)

![Flux-weakening voltage](docs/images/flux-weakening-voltage.png)

### Cross-saturation: correcting the torque deficit

The initial inverse flux LUTs approximated the two axes as separable. The report identifies neglected cross-saturation as the source of a systematic torque deficit at the maximum-torque operating point. The revised method inverts the coupled flux maps using scattered interpolation and resampling on a regular 256 × 256 flux grid.

| Model | Reported torque |
| --- | ---: |
| Initial slice-based LUTs (standalone test) | 12.352 Nm |
| Corrected coupled LUTs (integrated test) | approx. 12.84 Nm |

The report quantifies the initial deficit at approximately 3.8% and the corrected residual error below 0.1%. The corrected inversion also exposes local measurement noise in the supplied flux maps, producing a bounded transient oscillation in the integrated simulation.

![Initial torque tracking](docs/images/initial-torque-tracking.png)

### Integrated powertrain

The complete average-model powertrain couples the converter DC-link voltage with the inverter load and FOC voltage limit. In the documented below-base-speed operating point, the DC link reaches 800 V at 50 ms, and the torque settles at approximately 12.84 Nm following the torque ramp.

![Integrated Simulink model](docs/images/full-system-model.png)

![Integrated system torque tracking](docs/images/full-system-torque-tracking.png)

## Repository structure

```text
.
├── dc-dc-converter/         # Converter model, sizing and plots
├── inverter-motor-control/  # Motor drive, FOC and test plots
├── full-system/             # Integrated powertrain model and plots
├── docs/                    # Report and original figures
├── AUTHORS.md
├── .gitignore
└── README.md
```

Each simulation folder retains its own copy of `Data11.mat` and `Project_group_7.m` to preserve the original relative-path workflow.

## Running the simulations

**Requirements:** MATLAB and Simulink R2025b, as specified by the original team instructions. Additional toolbox requirements have not been independently verified.

Clone or download the repository. In MATLAB, set the Current Folder to the desired simulation directory. Run the initialization script, open the model, select the documented test if applicable, run the simulation using its preset Stop Time, and then run the corresponding plotting script. The initialization script computes both preliminary and corrected inverse LUTs; the models are already wired to their intended tables.

### 1. DC-DC converter

Set Current Folder to `dc-dc-converter/` and run:

```matlab
Project_group_7
open_system('Converter_control_model')
```

Set the Manual Switch to `duty` for the averaged model or `q` for the switched model. Run the model, then execute:

```matlab
plot_DCDC_converter
```

Repeat with the other switch position to compare both representations.

### 2. Inverter and motor control

Set Current Folder to `inverter-motor-control/` and run:

```matlab
Project_group_7
open_system('inverter_eMotor_FOC_CONTROL')
```

Both Manual Switch blocks must be set together. For the below-base-speed torque ramp, set both to `test 1` (upper), run the model and execute:

```matlab
plot_test_below_base_speed
```

For the flux-weakening operating point, set both to `test 2` (lower), run the model and execute:

```matlab
plot_test_flux_weakening
```

Mixed switch positions do not reproduce the documented tests.

### 3. Full system

Set Current Folder to `full-system/` and run:

```matlab
Project_group_7
open_system('full_model')
```

Run the model with its existing startup sequence; no switches need to be configured. Then execute:

```matlab
plot_test_full_model
```

## Scope and limitations

- This is an academic simulation project, not a validated production traction controller.
- The full-system simulation uses averaged converter models at a documented operating point; it does not establish performance over a complete vehicle driving cycle.
- The original MATLAB scripts, Simulink models and datasets were preserved during portfolio reorganization. Simulations have not been rerun after moving the folders.
- The numerical results and figures are from the original team report.

## Documentation and authors

- [Full project report](docs/project-report.pdf)
- [Original report figures](docs/images/)
- [Authors and attribution](AUTHORS.md)

Developed collaboratively by **Francesco Leopizzi, Antonio Marinelli, Francesco Mariani and Antonio Tarantini** as Group 7. No individual contribution breakdown is claimed. `Data11.mat` is course-supplied data, not original work of the team. No new license is assigned by this portfolio reorganization.
