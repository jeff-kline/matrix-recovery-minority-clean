-- SPDX-License-Identifier: GPL-3.0-only
import Mathlib.Tactic

/-! Toolchain check for the Lean branch; replaced as the formalization grows. -/

namespace MinorityClean

theorem toolchain_check : (1 : ℝ) + 1 = 2 := by norm_num

end MinorityClean
