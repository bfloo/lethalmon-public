# Illusion : ce que le camp adverse croit voir.
#
# PSDK copie l'apparence du déguisement (espèce, forme, nom, sexe, Ball) mais
# laisse au battler ses vrais types, à raison : les dégâts réels doivent viser
# Zoroark. Seulement l'aperçu d'efficacité et l'IA lisent ces mêmes types et
# voyaient donc à travers le déguisement (Zoroark de Hisui déguisé en Runerigus :
# Électrik affiché x1 au lieu de x0, et l'IA qui ne tombe jamais dans le piège).
#
# Ici, pendant un calcul fait « du point de vue » d'un camp (aperçu du joueur,
# réflexion de l'IA), une créature adverse sous Illusion répond avec les types
# du déguisement. Hors de ce contexte (vrais dégâts, messages d'efficacité) rien
# ne change. Un changement de type annoncé en combat (Détrempage, Halloween…)
# reste visible, comme dans les jeux officiels.
module Battle
  module IllusionPerception
    @viewer_banks = []

    class << self
      # Exécute le bloc du point de vue d'un camp
      # @param bank [Integer, nil] camp qui observe (nil = vérité)
      def as_seen_by(bank)
        @viewer_banks.push(bank)
        yield
      ensure
        @viewer_banks.pop
      end

      # Exécute le bloc en voyant la vérité, quel que soit le contexte
      def truth
        saved = @viewer_banks
        @viewer_banks = []
        yield
      ensure
        @viewer_banks = saved
      end

      # @return [Integer, nil] camp qui observe actuellement
      def viewer_bank
        @viewer_banks.last
      end
    end
  end

  module AI
    # Toute décision de l'IA est prise avec ce que son camp voit
    module IllusionPerceptionAI
      def trigger
        IllusionPerception.as_seen_by(bank) { super }
      end

      def request_switch(who)
        IllusionPerception.as_seen_by(bank) { super }
      end
    end

    # Les IA filles qui redéfinissent request_switch sans super (Run & Bun)
    # doivent aussi être enveloppées, y compris celles chargées plus tard.
    module IllusionPerceptionAIInherited
      def inherited(subclass)
        super
        subclass.prepend(IllusionPerceptionAI)
      end
    end

    Base.prepend(IllusionPerceptionAI)
    ObjectSpace.each_object(Class).select { |klass| klass < Base }.each { |klass| klass.prepend(IllusionPerceptionAI) }
    Base.singleton_class.prepend(IllusionPerceptionAIInherited)
  end
end

module PFM
  class PokemonBattler
    module IllusionPerceivedIdentity
      # Retient les vrais types au moment où le déguisement se pose, pour savoir
      # plus tard si un changement de type a été montré à l'adversaire.
      # @param pokemon [PFM::PokemonBattler, nil]
      def illusion=(pokemon)
        super
        @illusion_real_types = @illusion ? Battle::IllusionPerception.truth { [type1, type2, type3] } : nil
      end

      def type1
        perceived_illusion_type(0) || super
      end

      def type2
        perceived_illusion_type(1) || super
      end

      def type3
        perceived_illusion_type(2) || super
      end

      # Un Zoroark chromatique forcé (@shiny) trahissait le déguisement par
      # son sprite et ses étincelles : on montre la chromaticité du déguisement.
      # (Celle tirée du code est déjà copiée par PSDK via @code.)
      def shiny?
        return @illusion.shiny? if @illusion && !ILLUSION_PROOF_SCENES.include?($scene.class)

        super
      end
      alias shiny shiny?

      # PSDK mémorise db_symbol avant le déguisement : il reste celui de Zoroark,
      # ce qui garde justes les mécaniques liées à l'espèce. L'adversaire, lui,
      # voit l'espèce du déguisement (test « déjà vu » de l'aperçu, règles d'IA).
      def db_symbol
        return @illusion.db_symbol if @illusion && seen_by_opponent?

        super
      end

      private

      # @return [Boolean] le calcul en cours se fait du point de vue du camp adverse
      def seen_by_opponent?
        viewer = Battle::IllusionPerception.viewer_bank
        !viewer.nil? && viewer != bank
      end

      # @param index [Integer] 0, 1 ou 2
      # @return [Integer, nil] type vu par le camp observateur, nil = vrai type
      def perceived_illusion_type(index)
        return nil unless @illusion && @illusion_real_types && seen_by_opponent?

        perceived_illusion_types&.at(index)
      end

      # @return [Array<Integer>, nil]
      def perceived_illusion_types
        Battle::IllusionPerception.truth do
          real = [type1, type2, type3]
          snapshot = @illusion_real_types
          # Types principaux changés devant l'adversaire : le déguisement ne les cache plus
          next nil if real[0] != snapshot[0] || real[1] != snapshot[1]

          disguise = @illusion
          third = real[2] == snapshot[2] ? disguise.type3 : real[2]
          next [disguise.type1, disguise.type2, third]
        end
      end
    end

    prepend IllusionPerceivedIdentity
  end
end
