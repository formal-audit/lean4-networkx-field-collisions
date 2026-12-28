module

public import Std

/-!
# Dictionary fields, graph headers and edge emission

A key maps to an optional value. Fields are applied from left to right.
The graph model concerns a simple undirected source, with no loops.
-/

@[expose] public section

namespace Fields

abbrev Attrs (K A : Type) := K → Option A

variable {K A : Type}

/-- Python dictionary construction, updating an existing mapping. -/
def write [DecidableEq K] (a : Attrs K A) : List (K × A) → Attrs K A
  | [] => a
  | (k,v) :: fs => write (fun x => if x = k then some v else a x) fs

def names (fs : List (K × A)) := fs.map Prod.fst

def strip [DecidableEq K] (ks : List K) (a : Attrs K A) : Attrs K A :=
  fun x => if x ∈ ks then none else a x

def Separate (a : Attrs K A) (ks : List K) := ∀ x ∈ ks, a x = none

def Agrees (fs : List (K × A)) :=
  ∀ k v w, (k,v) ∈ fs → (k,w) ∈ fs → v = w

def Faithful [DecidableEq K] (a : Attrs K A) (fs : List (K × A)) : Prop :=
  strip (names fs) (write a fs) = a ∧
  ∀ k v, (k,v) ∈ fs → write a fs k = some v

def check [DecidableEq K] (a : Attrs K A) (ks : List K) :=
  decide ks.Nodup && ks.all (fun x => (a x).isNone)

/-- Only the flag and the possibly conflicting node table affect the directedness query. -/
inductive Slot (V : Type)
  | flag (value : Bool)
  | rows (entries : List V)

variable {V : Type}

def directed (key : String) (vs : List V) : Bool :=
  let fields := [("directed", Slot.flag false), (key, Slot.rows vs)]
  match write (fun _ => none) fields "directed" with
  | some (.flag b) => b
  | some (.rows xs) => !xs.isEmpty
  | none => false

abbrev Relation (V : Type) := V → V → Prop

def Simple (G : Relation V) : Prop :=
  (∀ x y, G x y → G y x) ∧ (∀ x, ¬ G x x)

/-- The edge iterator emits at x unless y has already been visited. -/
def emits (x y : V) : List V → Prop
  | [] => False
  | u :: us => u = x ∨ (u ≠ y ∧ emits x y us)

def read (G : Relation V) (key : String) (vs : List V) : Relation V :=
  fun x y => G x y ∧ emits x y vs ∨
    (directed key vs = false ∧ G y x ∧ emits y x vs)

/-- Every pair in the undirected support receives a direction. -/
def Covers (G D : Relation V) : Prop :=
  ∀ x y, G x y ↔ D x y ∨ D y x

inductive Reach (D : Relation V) : Relation V
  | edge {x y : V} : D x y → Reach D x y
  | extend {x y z : V} : Reach D x y → D y z → Reach D x z

def Acyclic (D : Relation V) : Prop := ∀ x, ¬ Reach D x x

end Fields

open Fields

namespace FieldsChallenge

variable {K A : Type} [DecidableEq K]

theorem recover (a : Attrs K A) (fs : List (K × A)) :
    strip (names fs) (write a fs) = strip (names fs) a := by sorry

theorem indistinguishable (a b : Attrs K A) (fs : List (K × A)) :
    write a fs = write b fs ↔ ∀ x, x ∉ names fs → a x = b x := by sorry

theorem fiber (a : Attrs K A) (fs : List (K × A)) :
    ∃ f : ({k // k ∈ names fs} → Option A) → Attrs K A,
      Function.Injective f ∧ ∀ u, write (f u) fs = write a fs := by sorry

theorem faithful_iff (a : Attrs K A) (fs : List (K × A)) :
    Faithful a fs ↔ Separate a (names fs) ∧ Agrees fs := by sorry

theorem uniform_guard (a : Attrs K A) (ks : List K) (p q : A) (hne : p ≠ q) :
    check a ks = true ↔ ∀ fs, names fs = ks → Faithful a fs := by sorry

variable {V : Type}

theorem safe_header (G : Relation V) (hG : Simple G)
    (vs : List V) (hall : ∀ x, x ∈ vs) : read G "nodes" vs = G := by sorry

theorem orientations (G D : Relation V) (hG : Simple G)
    (vs : List V) (hn : vs.Nodup) (hall : ∀ x, x ∈ vs) :
    (∃ us, us.Perm vs ∧ read G "directed" us = D) ↔ Covers G D ∧ Acyclic D := by sorry

end FieldsChallenge
