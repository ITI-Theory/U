---
title: The UAT, in the order it is done
# Every open box that names the UAT, in the order of the run: the machine's checks, the run itself (HAL uat, the
# steps in uat/checklist.yaml), the hardware tried in it, then what follows it. Reorder by moving lines (dd, p).
filter:
  - open word:uat status:live
  - open tag:area.uat status:live
group: manual
sort: manual
---

## 1 · Before: the machine's checks
- ISS-138: `bin/release-check`
- ISS-138: at the release: read the builds

## 2 · The run: HAL uat
- ISS-114: UAT reading and the app walk
- ISS-001: run the UAT inside the Soma Machine
- ISS-001: NotebookLM UAT from
- ISS-105: the levels view in the shell

## 3 · Hardware and the studio, tried in the UAT
- ISS-118: the proof of concept, UAT `audio-poc`
- ISS-091: to test in UAT with a real strap
- ISS-111: Name the tested arm band
- ISS-120: hal-live-workflow
- ISS-081: the Studio manuals notebook

## 4 · After: what the UAT unlocks
- ISS-001: the affidavit is done
- ISS-001: Set P21 to pending-upload
- ISS-001: HAL-UAT becomes H-AL's production notebook
- ISS-001: refresh H-AL's memory
