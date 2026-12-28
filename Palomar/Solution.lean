module

public import Fields

@[expose] public section

open Fields

namespace FieldsChallenge

variable {K A : Type} [DecidableEq K]

theorem recover (a : Attrs K A) (fs : List (K × A)) :
    strip (names fs) (write a fs) = strip (names fs) a :=
  Fields.recover a fs

theorem indistinguishable (a b : Attrs K A) (fs : List (K × A)) :
    write a fs = write b fs ↔ ∀ x, x ∉ names fs → a x = b x :=
  Fields.indistinguishable a b fs

theorem fiber (a : Attrs K A) (fs : List (K × A)) :
    ∃ f : ({k // k ∈ names fs} → Option A) → Attrs K A,
      Function.Injective f ∧ ∀ u, write (f u) fs = write a fs :=
  Fields.fiber a fs

theorem faithful_iff (a : Attrs K A) (fs : List (K × A)) :
    Faithful a fs ↔ Separate a (names fs) ∧ Agrees fs :=
  Fields.faithful_iff a fs

theorem uniform_guard (a : Attrs K A) (ks : List K) (p q : A) (hne : p ≠ q) :
    check a ks = true ↔ ∀ fs, names fs = ks → Faithful a fs :=
  Fields.uniform_guard a ks p q hne

variable {V : Type}

theorem safe_header (G : Relation V) (hG : Simple G)
    (vs : List V) (hall : ∀ x, x ∈ vs) : read G "nodes" vs = G :=
  Fields.safe_header G hG vs hall

theorem orientations (G D : Relation V) (hG : Simple G)
    (vs : List V) (hall : ∀ x, x ∈ vs) :
    (∃ us, us.Perm vs ∧ read G "directed" us = D) ↔ Covers G D ∧ Acyclic D :=
  Fields.orientations G D hG vs hall

end FieldsChallenge
