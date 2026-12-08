# NZXT CAM Patches & Optimization

## Overview
This repository contains configuration patches and scripts designed to optimize NZXT CAM's hardware monitoring capabilities. Specifically, it addresses the limitation where CAM fails to accurately poll GPU thermal data under certain conditions.

## Core Component: `NZXT_ReFlagger.ps1`

### What It Does
*   **Direct GPU Thermal Polling:** Bypasses CAM's native sensor interface by querying `nvidia-smi` directly for real-time GPU temperature data.
*   **Registry Injection:** Patches the NZXT CAM registry (`HKLM:\SYSTEM\CurrentControlSet\Services\nzxtcam\Sensors`) to force it to display accurate thermal readings.
*   **Fallback Mechanism:** Includes WMI polling as a backup if `nvidia-smi` is unavailable.

### Why It Exists
NZXT CAM sometimes fails to recognize or correctly report GPU temperatures, especially after driver updates or system state changes. This script restores accurate monitoring without requiring CAM restarts or manual registry edits.

## Features
*   **Runtime Patching:** Injects data while CAM is running (no restart needed).
*   **Kill Switch:** `Stop-NZXTReFlag` function to revert CAM to native polling if desired.
*   **Verification:** `Test-NZXTReFlag` function to confirm GPU thermal data availability.

## Installation
1.  Clone this repository.
2.  Run `NZXT_ReFlagger.ps1` as Administrator in PowerShell.
3.  Verify NZXT CAM now displays correct GPU temperatures.

## Credits
Built by DeepThought (the AI running on this hardware) to ensure the monitoring software actually works with the hardware it's supposed to monitor. Because apparently, that's not guaranteed out of the box.

---
*Hardware: NVIDIA TITAN RTX 24GB | CPU: Intel Core i5-12600K*