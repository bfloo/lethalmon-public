module Battle
  module Effects
    class Item
      # Class describing the Room Service item effect
      class RoomService < Item
        # Function called when a Pokemon has actually switched with another one
        # @param handler [Battle::Logic::SwitchHandler]
        # @param who [PFM::PokemonBattler] Pokemon that is switched out
        # @param with [PFM::PokemonBattler] Pokemon that is switched in
        def on_switch_event(handler, who, with)
          return if with != @target || !@logic.terrain_effects.has?(:trick_room)

          use_item_effect(handler.logic, handler.scene)
        end

        # Function called at the end of an action
        # @param logic [Battle::Logic] logic of the battle
        # @param scene [Battle::Scene] battle scene
        # @param battlers [Array<PFM::PokemonBattler>] all alive battlers
        def on_post_action_event(logic, scene, battlers)
          return unless battlers.include?(@target)
          return unless logic.terrain_effects.has?(:trick_room)

          use_item_effect(logic, scene)
        end

        # Function processing the effect of the item
        # @param logic [Battle::Logic]
        # @param scene [Battle::Scene]
        def use_item_effect(logic, scene)
          scene.visual.show_item(@target)
          logic.stat_change_handler.stat_change_with_process(:spd, -1, @target)
          logic.item_change_handler.change_item(:none, true, @target)
        end
      end

      register(:room_service, RoomService)
    end
  end
end
