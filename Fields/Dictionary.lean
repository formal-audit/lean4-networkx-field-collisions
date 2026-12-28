module

public import Fields.Defs

/-! # What a dictionary with later internal writes retains -/

@[expose] public section

namespace Fields

variable {K A : Type} [DecidableEq K]

theorem untouched (a : Attrs K A) (fs : List (K × A)) {x : K}
    (hx : x ∉ names fs) : write a fs x = a x := by
  induction fs generalizing a with
  | nil => rfl
  | cons f fs ih =>
    rcases f with ⟨k,v⟩
    simp only [names, List.map_cons, List.mem_cons, not_or] at hx
    exact (ih _ hx.2).trans (ite_eq_right hx.1)

theorem last_value (fs : List (K × A)) {x : K} (hx : x ∈ names fs) :
    ∃ v, (x,v) ∈ fs ∧ ∀ a, write a fs x = some v := by
  induction fs with
  | nil => simp [names] at hx
  | cons f fs ih =>
    rcases f with ⟨k,v⟩
    by_cases ht : x ∈ names fs
    · obtain ⟨w, hw, h⟩ := ih ht
      exact ⟨w, List.mem_cons_of_mem _ hw, fun a => h _⟩
    · have hk : x = k := (List.mem_cons.mp hx).resolve_right ht
      subst k
      exact ⟨v, List.mem_cons_self, fun a => (untouched _ fs ht).trans (ite_eq_left rfl)⟩

theorem recover (a : Attrs K A) (fs : List (K × A)) :
    strip (names fs) (write a fs) = strip (names fs) a := by
  funext k
  by_cases h : k ∈ names fs
  · simp [strip, h]
  · simp [strip, h, untouched a fs h]

theorem indistinguishable (a b : Attrs K A) (fs : List (K × A)) :
    write a fs = write b fs ↔ ∀ x, x ∉ names fs → a x = b x := by
  constructor
  · intro h x hx
    rw [← untouched a fs hx, ← untouched b fs hx, h]
  · intro h
    funext x
    by_cases hx : x ∈ names fs
    · obtain ⟨v, _, hl⟩ := last_value fs hx
      rw [hl, hl]
    · rw [untouched a fs hx, untouched b fs hx, h x hx]

theorem fiber (a : Attrs K A) (fs : List (K × A)) :
    ∃ f : ({k // k ∈ names fs} → Option A) → Attrs K A,
      Function.Injective f ∧ ∀ u, write (f u) fs = write a fs := by
  refine ⟨fun u k => if h : k ∈ names fs then u ⟨k,h⟩ else a k, ?_, ?_⟩
  · intro u v e
    funext x
    have h := congrFun e x.val
    simpa [x.property] using h
  · intro u
    apply (indistinguishable _ _ _).mpr
    intro x hx
    simp [hx]

theorem faithful_iff (a : Attrs K A) (fs : List (K × A)) :
    Faithful a fs ↔ Separate a (names fs) ∧ Agrees fs := by
  unfold Faithful
  rw [recover]
  constructor
  · rintro ⟨h, ok⟩
    refine ⟨fun k hk => ?_, fun k v w hv hw => ?_⟩
    · have he := congrFun h k
      simpa [strip, hk] using he.symm
    · exact Option.some.inj ((ok k v hv).symm.trans (ok k w hw))
  · rintro ⟨hg, ha⟩
    constructor
    · funext k
      by_cases hk : k ∈ names fs
      · simp [strip, hk, hg k hk]
      · simp [strip, hk]
    · intro k v hv
      obtain ⟨w,hw,h⟩ := last_value fs (x := k) (List.mem_map_of_mem hv)
      rw [h, ha k w v hw hv]

omit [DecidableEq K] in
theorem agrees_of_nodup {fs : List (K × A)} (h : (names fs).Nodup) : Agrees fs := by
  induction fs with
  | nil => simp [Agrees]
  | cons f fs ih =>
    rcases f with ⟨x,b⟩
    have hd : x ∉ names fs ∧ (names fs).Nodup := List.nodup_cons.mp h
    intro k v w hv hw
    rcases List.mem_cons.mp hv with he | hv
    · cases he
      rcases List.mem_cons.mp hw with he | hw
      · exact congrArg Prod.snd he.symm
      · exact False.elim (hd.1 (List.mem_map_of_mem hw))
    · rcases List.mem_cons.mp hw with he | hw
      · cases he
        exact False.elim (hd.1 (List.mem_map_of_mem hv))
      · exact ih hd.2 k v w hv hw

omit [DecidableEq K] in
theorem nodup_of_agrees (ks : List K) (p q : A) (hne : p ≠ q)
    (h : ∀ fs : List (K × A), names fs = ks → Agrees fs) : ks.Nodup := by
  induction ks with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    apply List.nodup_cons.mpr
    constructor
    · intro hx
      let rest := xs.map (fun k => (k,q))
      have hr : (x,q) ∈ rest := List.mem_map_of_mem hx
      have ha := h ((x,p) :: rest) (by simp [rest, names, Function.comp_def])
      exact hne (ha x p q List.mem_cons_self (List.mem_cons_of_mem _ hr))
    · apply ih
      intro fs hf k v w hv hw
      have ha := h ((x,p) :: fs) (congrArg (x :: ·) hf)
      exact ha k v w (List.mem_cons_of_mem _ hv) (List.mem_cons_of_mem _ hw)

theorem uniform_guard (a : Attrs K A) (ks : List K) (p q : A) (hne : p ≠ q) :
    check a ks = true ↔ ∀ fs, names fs = ks → Faithful a fs := by
  have hc : check a ks = true ↔ ks.Nodup ∧ Separate a ks := by
    simp [check, Separate]
  rw [hc]
  constructor
  · rintro ⟨hn,ha⟩ fs hf
    exact (faithful_iff a fs).mpr ⟨hf.symm ▸ ha, agrees_of_nodup (hf.symm ▸ hn)⟩
  · intro h
    constructor
    · exact nodup_of_agrees ks p q hne fun fs hf => ((faithful_iff a fs).mp (h fs hf)).2
    · let fs := ks.map (fun k => (k,p))
      have hf : names fs = ks := by simp [names, fs, Function.comp_def]
      exact hf ▸ ((faithful_iff a fs).mp (h fs hf)).1

end Fields
