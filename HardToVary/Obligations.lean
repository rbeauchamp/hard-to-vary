module

@[expose] public section

namespace HardToVary

universe u v w

structure ExplanatoryFramework (Model : Type u) (Hyp : Type v) (Obs : Type w) where
  satisfiesBg : Model → Prop
  satisfiesHyp : Model → Hyp → Prop
  satisfiesObs : Model → Obs → Prop
  target : Obs
  strictSub : Hyp → Hyp → Prop
  perturb : Hyp → Hyp → Prop
  complexity : Hyp → Nat

namespace ExplanatoryFramework

variable {Model : Type u} {Hyp : Type v} {Obs : Type w}
variable (F : ExplanatoryFramework Model Hyp Obs)

def Consistent (h : Hyp) : Prop :=
  ∃ m : Model, F.satisfiesBg m ∧ F.satisfiesHyp m h

def Entails (h : Hyp) (obs : Obs) : Prop :=
  ∀ m : Model, F.satisfiesBg m → F.satisfiesHyp m h → F.satisfiesObs m obs

def Adequate (h : Hyp) : Prop :=
  F.Entails h F.target

def Minimal (h : Hyp) : Prop :=
  ∀ h' : Hyp, F.strictSub h' h →
    ∃ m : Model, F.satisfiesBg m ∧ F.satisfiesHyp m h' ∧ ¬ F.satisfiesObs m F.target

def LocallyRigid (h : Hyp) : Prop :=
  ∀ h' : Hyp, F.perturb h h' →
    ∃ m : Model, F.satisfiesBg m ∧ F.satisfiesHyp m h' ∧ ¬ F.satisfiesObs m F.target

def HasNovelReach (h : Hyp) : Prop :=
  ∃ oNovel : Obs,
    F.Entails h oNovel ∧
    ∃ m : Model, F.satisfiesBg m ∧ F.satisfiesObs m F.target ∧ ¬ F.satisfiesObs m oNovel

def RefutedBy (h : Hyp) (obs : Obs) : Prop :=
  ∃ m : Model, F.satisfiesBg m ∧ F.satisfiesHyp m h ∧ ¬ F.satisfiesObs m obs

def SeparatesRivals (h₁ h₂ : Hyp) (oNovel : Obs) : Prop :=
  F.Entails h₁ oNovel ∧ F.RefutedBy h₂ oNovel

end ExplanatoryFramework

structure HardToVaryExplanation {Model : Type u} {Hyp : Type v} {Obs : Type w}
    (F : ExplanatoryFramework Model Hyp Obs) (h : Hyp) : Prop where
  consistent : F.Consistent h
  adequate : F.Adequate h
  minimal : F.Minimal h
  locallyRigid : F.LocallyRigid h
  novelReach : F.HasNovelReach h

structure CodePremiseCert (Premise : Prop) : Prop where
  verified : Premise

theorem consistent_bg_of_hardToVary {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (cert : HardToVaryExplanation F h) :
    ∃ m : Model, F.satisfiesBg m := by
  rcases cert.consistent with ⟨m, hbg, _⟩
  exact ⟨m, hbg⟩

theorem target_satisfiable_of_hardToVary {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (cert : HardToVaryExplanation F h) :
    ∃ m : Model, F.satisfiesBg m ∧ F.satisfiesObs m F.target := by
  rcases cert.consistent with ⟨m, hbg, hhyp⟩
  exact ⟨m, hbg, cert.adequate m hbg hhyp⟩

theorem not_adequate_of_strictSub {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h h' : Hyp}
    (hmin : F.Minimal h) (hsub : F.strictSub h' h) :
    ¬ F.Adequate h' := by
  intro hadeq
  rcases hmin h' hsub with ⟨m, hbg, hhyp, hnotObs⟩
  exact hnotObs (hadeq m hbg hhyp)

theorem not_adequate_of_perturb {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h h' : Hyp}
    (hrigid : F.LocallyRigid h) (hpert : F.perturb h h') :
    ¬ F.Adequate h' := by
  intro hadeq
  rcases hrigid h' hpert with ⟨m, hbg, hhyp, hnotObs⟩
  exact hnotObs (hadeq m hbg hhyp)

theorem not_entailed_by_target_of_novelReach {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (hreach : F.HasNovelReach h) :
    ∃ oNovel : Obs,
      F.Entails h oNovel ∧
      ¬ (∀ m : Model, F.satisfiesBg m → F.satisfiesObs m F.target → F.satisfiesObs m oNovel) := by
  rcases hreach with ⟨oNovel, hent, m, hbg, hobs, hnotNovel⟩
  exact ⟨oNovel, hent, fun htriv => hnotNovel (htriv m hbg hobs)⟩

theorem not_minimal_of_self_sub {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (hadeq : F.Adequate h) (hself : F.strictSub h h) :
    ¬ F.Minimal h :=
  fun hmin => not_adequate_of_strictSub hmin hself hadeq

theorem not_locallyRigid_of_self_perturb {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (hadeq : F.Adequate h) (hself : F.perturb h h) :
    ¬ F.LocallyRigid h :=
  fun hrigid => not_adequate_of_perturb hrigid hself hadeq

theorem entails_conj_of_hardToVary {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (cert : HardToVaryExplanation F h) :
    ∃ oNovel : Obs,
      ∀ m : Model, F.satisfiesBg m → F.satisfiesHyp m h →
        F.satisfiesObs m F.target ∧ F.satisfiesObs m oNovel := by
  rcases cert.novelReach with ⟨oNovel, hent, _⟩
  exact ⟨oNovel, fun m hbg hhyp => ⟨cert.adequate m hbg hhyp, hent m hbg hhyp⟩⟩

theorem not_entails_of_refutedBy {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp} {obs : Obs}
    (href : F.RefutedBy h obs) : ¬ F.Entails h obs := by
  rcases href with ⟨m, hbg, hhyp, hnotObs⟩
  exact fun hent => hnotObs (hent m hbg hhyp)

theorem not_adequate_of_refutedBy_target {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h : Hyp}
    (href : F.RefutedBy h F.target) : ¬ F.Adequate h :=
  not_entails_of_refutedBy href

theorem rivals_separated_not_both_entail {Model : Type u} {Hyp : Type v} {Obs : Type w}
    {F : ExplanatoryFramework Model Hyp Obs} {h₁ h₂ : Hyp} {oNovel : Obs}
    (hsep : F.SeparatesRivals h₁ h₂ oNovel) :
    F.Entails h₁ oNovel ∧ ¬ F.Entails h₂ oNovel :=
  ⟨hsep.1, not_entails_of_refutedBy hsep.2⟩

end HardToVary
