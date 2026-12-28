module

public import Fields.Defs

/-! # The directed graph obtained when the node table shadows the flag -/

@[expose] public section

namespace Fields

variable {V : Type}

/-- The scan depends only on which endpoint appears first. -/
theorem scan [DecidableEq V] {x y : V} (hne : x ≠ y) (vs : List V) :
    emits x y vs ↔ vs.idxOf x < vs.idxOf y := by
  induction vs with
  | nil => simp [emits]
  | cons u us ih =>
    by_cases hx : u = x
    · subst u
      simp [emits, List.idxOf_cons, hne]
    · by_cases hy : u = y <;> simp [emits, List.idxOf_cons, hx, hy, ih, Ne.symm hne]

theorem either_way [DecidableEq V] {x y : V} (hne : x ≠ y) {vs : List V}
    (hx : x ∈ vs) : emits x y vs ∨ emits y x vs := by
  rw [scan hne, scan (Ne.symm hne)]
  have unequal : vs.idxOf x ≠ vs.idxOf y := by
    intro he
    have hit := List.getElem_idxOf (List.idxOf_lt_length_of_mem hx)
    simp only [he, List.getElem_idxOf] at hit
    exact hne hit.symm
  omega

theorem simple_ne {G : Relation V} (hG : Simple G) {x y : V} (h : G x y) : x ≠ y := by
  intro he
  subst y
  exact hG.2 x h

theorem safe_header (G : Relation V) (hG : Simple G)
    (vs : List V) (hall : ∀ x, x ∈ vs) : read G "nodes" vs = G := by
  classical
  have flag : directed "nodes" vs = false := by simp [directed, write]
  funext x y
  apply propext
  constructor
  · rintro (⟨h,_⟩ | ⟨_,h,_⟩)
    · exact h
    · exact hG.1 y x h
  · intro h
    rcases either_way (simple_ne hG h) (hall x) with h1|h2
    · exact Or.inl ⟨h,h1⟩
    · exact Or.inr ⟨flag,hG.1 x y h,h2⟩

theorem shadow [DecidableEq V] {G : Relation V} (hG : Simple G)
    {vs : List V} (hall : ∀ x, x ∈ vs) (x y : V) :
    read G "directed" vs x y ↔ G x y ∧ vs.idxOf x < vs.idxOf y := by
  have flag : directed "directed" vs = true := by
    have hn : vs ≠ [] := by intro he; simpa [he] using hall x
    cases vs with
    | nil => contradiction
    | cons => simp [directed, write]
  by_cases h : G x y
  · simp [read, flag, scan (simple_ne hG h) vs, h]
  · simp [read, flag, h]

theorem forward {D : Relation V} (rank : V → Nat)
    (h : ∀ u v, D u v → rank u < rank v) :
    ∀ {x y}, Reach D x y → rank x < rank y := by
  intro x y p
  induction p with
  | edge e => exact h _ _ e
  | extend _ e ih => exact Nat.lt_trans ih (h _ _ e)

theorem forward_order [DecidableEq V] {D : Relation V} (vs : List V)
    (h : ∀ u v, D u v → vs.idxOf u < vs.idxOf v) : Acyclic D :=
  fun _ hx => Nat.lt_irrefl _ (forward vs.idxOf h hx)

theorem count_mono (vs : List V) (p q : V → Bool) (h : ∀ u, p u → q u) :
    vs.countP p ≤ vs.countP q := by
  induction vs with
  | nil => simp
  | cons v vs ih =>
    simp only [List.countP_cons]
    by_cases hv : p v
    · simp [hv, h v hv, ih]
    · simp [hv]; omega

theorem count_strict (vs : List V) (p q : V → Bool) (h : ∀ u, p u → q u)
    (x : V) (hx : x ∈ vs) (hp : ¬ p x) (hq : q x) :
    vs.countP p < vs.countP q := by
  induction vs with
  | nil => contradiction
  | cons v vs ih =>
    simp only [List.countP_cons]
    rcases List.mem_cons.mp hx with he | ht
    · subst v
      have hle := count_mono vs p q h
      simp [hp,hq]; omega
    · have hlt := ih ht
      by_cases hv : p v
      · simp [hv,h v hv,hlt]
      · simp [hv]; omega

/-- Predecessor sets increase strictly along arcs in a finite acyclic relation. -/
theorem increasing_rank (D : Relation V) (vs : List V)
    (hall : ∀ v, v ∈ vs) (hD : Acyclic D) :
    ∃ rank : V → Nat, ∀ u v, D u v → rank u < rank v := by
  classical
  let pred := fun v u => decide (Reach D u v)
  refine ⟨fun v => vs.countP (pred v), ?_⟩
  intro u v h
  apply count_strict vs _ _ _ u (hall u)
  · simp [pred,hD u]
  · exact decide_eq_true (Reach.edge h)
  · intro x hx
    exact decide_eq_true (Reach.extend (of_decide_eq_true hx) h)

theorem sorted_order [DecidableEq V] (rank : V → Nat) (vs : List V)
    (hall : ∀ v, v ∈ vs) :
    ∃ us : List V, us.Perm vs ∧ ∀ x y, rank x < rank y → us.idxOf x < us.idxOf y := by
  let le := fun x y => decide (rank x ≤ rank y)
  let us := vs.mergeSort le
  have hp : us.Perm vs := List.mergeSort_perm vs le
  have sorted : us.Pairwise (fun x y => rank x ≤ rank y) := by
    have trans' : ∀ a b c, le a b → le b c → le a c := by
      simp only [le, decide_eq_true_eq]
      exact fun _ _ _ => Nat.le_trans
    have total : ∀ a b, (le a b || le b a) = true := by
      intro a b
      simpa [le] using Nat.le_total (rank a) (rank b)
    simpa [le,us] using List.pairwise_mergeSort trans' total vs
  refine ⟨us,hp,?_⟩
  intro x y hxy
  have hx := List.idxOf_lt_length_of_mem (hp.mem_iff.mpr (hall x))
  have hy := List.idxOf_lt_length_of_mem (hp.mem_iff.mpr (hall y))
  by_cases he : us.idxOf x = us.idxOf y
  · have hit := List.getElem_idxOf hx
    simp only [he, List.getElem_idxOf] at hit
    simp [hit] at hxy
  · by_cases hlt : us.idxOf y < us.idxOf x
    · have hn := List.pairwise_iff_getElem.mp sorted _ _ hy hx hlt
      rw [List.getElem_idxOf, List.getElem_idxOf] at hn
      omega
    · omega

theorem orientations (G D : Relation V) (hG : Simple G)
    (vs : List V) (hall : ∀ x, x ∈ vs) :
    (∃ us, us.Perm vs ∧ read G "directed" us = D) ↔ Covers G D ∧ Acyclic D := by
  classical
  constructor
  · rintro ⟨us,hp,rfl⟩
    have ha : ∀ v, v ∈ us := fun v => hp.mem_iff.mpr (hall v)
    constructor
    · intro x y
      constructor
      · intro h
        rcases either_way (simple_ne hG h) (ha x) with h1 | h2
        · exact Or.inl (Or.inl ⟨h,h1⟩)
        · exact Or.inr (Or.inl ⟨hG.1 x y h,h2⟩)
      · rintro (h|h)
        · exact ((shadow hG ha _ _).mp h).1
        · exact hG.1 y x ((shadow hG ha _ _).mp h).1
    · exact forward_order us fun u v h => ((shadow hG ha u v).mp h).2
  · rintro ⟨cover,acyclic⟩
    obtain ⟨rank,h⟩ := increasing_rank D vs hall acyclic
    obtain ⟨us,hp,hs⟩ := sorted_order rank vs hall
    have ha : ∀ v, v ∈ us := fun v => hp.mem_iff.mpr (hall v)
    refine ⟨us,hp,?_⟩
    funext x y
    apply propext
    rw [shadow hG ha, cover]
    constructor
    · rintro ⟨h1|h2,hlt⟩
      · exact h1
      · exact False.elim (Nat.not_lt_of_ge (Nat.le_of_lt hlt) (hs y x (h y x h2)))
    · exact fun he => ⟨Or.inl he, hs x y (h x y he)⟩

end Fields
