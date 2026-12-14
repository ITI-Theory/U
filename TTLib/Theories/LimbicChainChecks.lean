/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.BoxChain
import TTLib.Theories.LimbicChains

/-!
# The certificate chains, checked a segment at a time, written by books/T-Theory/neuroscience/limbic_chains.py on
2026-12-14

Each theorem checks 3 links of a chain (`BoxChain.chainCheck`, decided by the kernel); one declaration per segment
keeps the kernel's memory small (a whole chain in one declaration grew past 13 GB). `BoxChain.chain_segs` composes them.
`fb3`: 41 segments; `loss`: 133 segments; `persist`: 3 segments. Generated: do not edit.
-/

namespace TTLib.Theories.LimbicChainChecks

open TTLib.Theories BoxChain

theorem fb3_seg_0 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 0)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_1 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 1)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_2 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 2)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_3 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 3)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_4 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 4)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_5 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 5)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_6 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 6)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_7 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 7)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_8 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 8)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_9 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 9)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_10 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 10)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_11 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 11)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_12 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 12)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_13 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 13)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_14 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 14)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_15 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 15)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_16 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 16)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_17 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 17)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_18 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 18)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_19 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 19)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_20 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 20)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_21 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 21)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_22 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 22)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_23 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 23)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_24 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 24)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_25 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 25)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_26 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 26)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_27 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 27)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_28 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 28)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_29 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 29)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_30 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 30)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_31 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 31)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_32 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 32)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_33 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 33)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_34 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 34)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_35 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 35)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_36 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 36)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_37 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 37)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_38 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 38)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_39 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 39)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_seg_40 : chainCheck 0 (((LimbicChains.fb3.drop (3 * 40)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem fb3_segs : ∀ k < 41, chainCheck 0 (((LimbicChains.fb3.drop (3 * k)).take (3 + 1)).map ofPacked) = true
  | 0, _ => fb3_seg_0
  | 1, _ => fb3_seg_1
  | 2, _ => fb3_seg_2
  | 3, _ => fb3_seg_3
  | 4, _ => fb3_seg_4
  | 5, _ => fb3_seg_5
  | 6, _ => fb3_seg_6
  | 7, _ => fb3_seg_7
  | 8, _ => fb3_seg_8
  | 9, _ => fb3_seg_9
  | 10, _ => fb3_seg_10
  | 11, _ => fb3_seg_11
  | 12, _ => fb3_seg_12
  | 13, _ => fb3_seg_13
  | 14, _ => fb3_seg_14
  | 15, _ => fb3_seg_15
  | 16, _ => fb3_seg_16
  | 17, _ => fb3_seg_17
  | 18, _ => fb3_seg_18
  | 19, _ => fb3_seg_19
  | 20, _ => fb3_seg_20
  | 21, _ => fb3_seg_21
  | 22, _ => fb3_seg_22
  | 23, _ => fb3_seg_23
  | 24, _ => fb3_seg_24
  | 25, _ => fb3_seg_25
  | 26, _ => fb3_seg_26
  | 27, _ => fb3_seg_27
  | 28, _ => fb3_seg_28
  | 29, _ => fb3_seg_29
  | 30, _ => fb3_seg_30
  | 31, _ => fb3_seg_31
  | 32, _ => fb3_seg_32
  | 33, _ => fb3_seg_33
  | 34, _ => fb3_seg_34
  | 35, _ => fb3_seg_35
  | 36, _ => fb3_seg_36
  | 37, _ => fb3_seg_37
  | 38, _ => fb3_seg_38
  | 39, _ => fb3_seg_39
  | 40, _ => fb3_seg_40
  | k + 41, h => absurd h (by omega)

theorem loss_seg_0 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 0)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_1 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 1)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_2 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 2)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_3 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 3)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_4 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 4)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_5 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 5)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_6 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 6)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_7 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 7)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_8 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 8)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_9 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 9)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_10 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 10)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_11 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 11)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_12 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 12)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_13 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 13)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_14 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 14)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_15 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 15)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_16 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 16)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_17 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 17)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_18 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 18)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_19 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 19)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_20 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 20)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_21 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 21)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_22 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 22)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_23 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 23)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_24 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 24)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_25 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 25)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_26 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 26)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_27 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 27)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_28 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 28)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_29 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 29)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_30 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 30)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_31 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 31)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_32 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 32)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_33 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 33)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_34 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 34)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_35 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 35)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_36 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 36)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_37 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 37)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_38 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 38)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_39 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 39)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_40 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 40)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_41 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 41)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_42 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 42)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_43 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 43)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_44 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 44)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_45 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 45)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_46 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 46)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_47 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 47)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_48 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 48)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_49 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 49)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_50 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 50)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_51 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 51)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_52 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 52)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_53 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 53)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_54 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 54)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_55 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 55)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_56 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 56)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_57 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 57)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_58 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 58)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_59 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 59)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_60 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 60)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_61 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 61)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_62 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 62)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_63 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 63)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_64 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 64)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_65 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 65)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_66 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 66)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_67 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 67)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_68 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 68)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_69 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 69)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_70 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 70)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_71 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 71)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_72 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 72)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_73 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 73)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_74 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 74)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_75 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 75)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_76 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 76)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_77 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 77)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_78 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 78)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_79 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 79)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_80 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 80)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_81 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 81)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_82 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 82)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_83 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 83)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_84 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 84)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_85 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 85)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_86 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 86)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_87 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 87)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_88 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 88)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_89 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 89)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_90 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 90)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_91 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 91)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_92 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 92)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_93 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 93)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_94 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 94)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_95 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 95)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_96 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 96)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_97 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 97)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_98 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 98)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_99 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 99)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_100 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 100)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_101 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 101)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_102 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 102)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_103 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 103)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_104 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 104)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_105 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 105)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_106 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 106)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_107 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 107)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_108 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 108)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_109 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 109)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_110 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 110)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_111 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 111)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_112 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 112)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_113 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 113)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_114 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 114)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_115 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 115)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_116 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 116)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_117 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 117)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_118 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 118)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_119 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 119)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_120 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 120)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_121 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 121)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_122 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 122)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_123 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 123)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_124 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 124)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_125 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 125)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_126 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 126)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_127 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 127)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_128 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 128)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_129 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 129)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_130 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 130)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_131 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 131)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_seg_132 : chainCheck lossBias (((LimbicChains.loss.drop (3 * 132)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem loss_segs : ∀ k < 133, chainCheck lossBias (((LimbicChains.loss.drop (3 * k)).take (3 + 1)).map ofPacked) = true
  | 0, _ => loss_seg_0
  | 1, _ => loss_seg_1
  | 2, _ => loss_seg_2
  | 3, _ => loss_seg_3
  | 4, _ => loss_seg_4
  | 5, _ => loss_seg_5
  | 6, _ => loss_seg_6
  | 7, _ => loss_seg_7
  | 8, _ => loss_seg_8
  | 9, _ => loss_seg_9
  | 10, _ => loss_seg_10
  | 11, _ => loss_seg_11
  | 12, _ => loss_seg_12
  | 13, _ => loss_seg_13
  | 14, _ => loss_seg_14
  | 15, _ => loss_seg_15
  | 16, _ => loss_seg_16
  | 17, _ => loss_seg_17
  | 18, _ => loss_seg_18
  | 19, _ => loss_seg_19
  | 20, _ => loss_seg_20
  | 21, _ => loss_seg_21
  | 22, _ => loss_seg_22
  | 23, _ => loss_seg_23
  | 24, _ => loss_seg_24
  | 25, _ => loss_seg_25
  | 26, _ => loss_seg_26
  | 27, _ => loss_seg_27
  | 28, _ => loss_seg_28
  | 29, _ => loss_seg_29
  | 30, _ => loss_seg_30
  | 31, _ => loss_seg_31
  | 32, _ => loss_seg_32
  | 33, _ => loss_seg_33
  | 34, _ => loss_seg_34
  | 35, _ => loss_seg_35
  | 36, _ => loss_seg_36
  | 37, _ => loss_seg_37
  | 38, _ => loss_seg_38
  | 39, _ => loss_seg_39
  | 40, _ => loss_seg_40
  | 41, _ => loss_seg_41
  | 42, _ => loss_seg_42
  | 43, _ => loss_seg_43
  | 44, _ => loss_seg_44
  | 45, _ => loss_seg_45
  | 46, _ => loss_seg_46
  | 47, _ => loss_seg_47
  | 48, _ => loss_seg_48
  | 49, _ => loss_seg_49
  | 50, _ => loss_seg_50
  | 51, _ => loss_seg_51
  | 52, _ => loss_seg_52
  | 53, _ => loss_seg_53
  | 54, _ => loss_seg_54
  | 55, _ => loss_seg_55
  | 56, _ => loss_seg_56
  | 57, _ => loss_seg_57
  | 58, _ => loss_seg_58
  | 59, _ => loss_seg_59
  | 60, _ => loss_seg_60
  | 61, _ => loss_seg_61
  | 62, _ => loss_seg_62
  | 63, _ => loss_seg_63
  | 64, _ => loss_seg_64
  | 65, _ => loss_seg_65
  | 66, _ => loss_seg_66
  | 67, _ => loss_seg_67
  | 68, _ => loss_seg_68
  | 69, _ => loss_seg_69
  | 70, _ => loss_seg_70
  | 71, _ => loss_seg_71
  | 72, _ => loss_seg_72
  | 73, _ => loss_seg_73
  | 74, _ => loss_seg_74
  | 75, _ => loss_seg_75
  | 76, _ => loss_seg_76
  | 77, _ => loss_seg_77
  | 78, _ => loss_seg_78
  | 79, _ => loss_seg_79
  | 80, _ => loss_seg_80
  | 81, _ => loss_seg_81
  | 82, _ => loss_seg_82
  | 83, _ => loss_seg_83
  | 84, _ => loss_seg_84
  | 85, _ => loss_seg_85
  | 86, _ => loss_seg_86
  | 87, _ => loss_seg_87
  | 88, _ => loss_seg_88
  | 89, _ => loss_seg_89
  | 90, _ => loss_seg_90
  | 91, _ => loss_seg_91
  | 92, _ => loss_seg_92
  | 93, _ => loss_seg_93
  | 94, _ => loss_seg_94
  | 95, _ => loss_seg_95
  | 96, _ => loss_seg_96
  | 97, _ => loss_seg_97
  | 98, _ => loss_seg_98
  | 99, _ => loss_seg_99
  | 100, _ => loss_seg_100
  | 101, _ => loss_seg_101
  | 102, _ => loss_seg_102
  | 103, _ => loss_seg_103
  | 104, _ => loss_seg_104
  | 105, _ => loss_seg_105
  | 106, _ => loss_seg_106
  | 107, _ => loss_seg_107
  | 108, _ => loss_seg_108
  | 109, _ => loss_seg_109
  | 110, _ => loss_seg_110
  | 111, _ => loss_seg_111
  | 112, _ => loss_seg_112
  | 113, _ => loss_seg_113
  | 114, _ => loss_seg_114
  | 115, _ => loss_seg_115
  | 116, _ => loss_seg_116
  | 117, _ => loss_seg_117
  | 118, _ => loss_seg_118
  | 119, _ => loss_seg_119
  | 120, _ => loss_seg_120
  | 121, _ => loss_seg_121
  | 122, _ => loss_seg_122
  | 123, _ => loss_seg_123
  | 124, _ => loss_seg_124
  | 125, _ => loss_seg_125
  | 126, _ => loss_seg_126
  | 127, _ => loss_seg_127
  | 128, _ => loss_seg_128
  | 129, _ => loss_seg_129
  | 130, _ => loss_seg_130
  | 131, _ => loss_seg_131
  | 132, _ => loss_seg_132
  | k + 133, h => absurd h (by omega)

theorem persist_seg_0 : chainCheck 0 (((LimbicChains.persist.drop (3 * 0)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem persist_seg_1 : chainCheck 0 (((LimbicChains.persist.drop (3 * 1)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem persist_seg_2 : chainCheck 0 (((LimbicChains.persist.drop (3 * 2)).take (3 + 1)).map ofPacked) = true := by
  decide +kernel

theorem persist_segs : ∀ k < 3, chainCheck 0 (((LimbicChains.persist.drop (3 * k)).take (3 + 1)).map ofPacked) = true
  | 0, _ => persist_seg_0
  | 1, _ => persist_seg_1
  | 2, _ => persist_seg_2
  | k + 3, h => absurd h (by omega)

end TTLib.Theories.LimbicChainChecks
