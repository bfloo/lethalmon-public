module Battle
  class Logic
    class BattleEndHandler
      # Store the outcome of the Celebi battle
      module CelebiAltarsResult
        def process
          super
          CelebiAltars.resolve_battle(logic)
        end
      end

      prepend CelebiAltarsResult
    end
  end

  class Scene
    # Play the music of the Celebi battle
    module CelebiAltarsBgm
      def pre_transition
        @battle_info.battle_bgm = CelebiAltars::BATTLE_BGM if @battle_info.battle_id == CelebiAltars::BATTLE_ID
        super
      end
    end

    prepend CelebiAltarsBgm
  end
end
