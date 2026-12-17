module Battle
  module Effects
    class PerishSongCustom < PositionTiedEffectBase
      # Create a new position tied effect
      # @param logic [Battle::Logic] logic used to get all the handler in order to allow the effect to work
      # @param bank [Integer] bank where the effect is tied
      # @param position [Integer] position where the effect is tied
      # @param counter [Integer] number of turn before the effect proc (including the current one)
      def initialize(logic, bank, position, counter = turn_count)
        super(logic, bank, position)
        @counter = counter
      end

      # Function called after damages were applied and when target died (post_damage_death)
      # @param handler [Battle::Logic::DamageHandler]
      # @param hp [Integer] number of hp (damage) dealt
      # @param target [PFM::PokemonBattler]
      # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
      # @param skill [Battle::Move, nil] Potential move used
      def on_post_damage_death(handler, hp, target, launcher, skill)
        return if target.bank == @bank
        return if launcher.nil? || launcher.bank != @bank || launcher.position != @position
        return unless skill

        reset_counter
        handler.scene.display_message_and_wait(ext_text(69,30))
      end

      # @param logic [Battle::Logic] logic of the battle
      # @param scene [Battle::Scene] battle scene
      # @param battlers [Array<PFM::PokemonBattler>] all alive battlers
      def on_end_turn_event(logic, scene, battlers)
        return unless battlers.include?(affected_pokemon)
        return if affected_pokemon.dead?

        new_counter = @counter - 1
        scene.visual.zv_show_perish_animation(affected_pokemon, @counter, new_counter)
        #message = parse_text_with_pokemon(19, 863, affected_pokemon, PFM::Text::NUMB[2] => (@counter - 1).to_s)
        #scene.display_message_and_wait(message)
        return unless triggered?

        logic.damage_handler.damage_change(affected_pokemon.max_hp, affected_pokemon)
      end

      # Get the name of the effect
      # @return [Symbol]
      def name
        return :perish_song_custom
      end

      # Function that updates the counter of the effect
      def update_counter
        return reset_counter if triggered?

        @counter -= 1
      end

      private

      # Function that reset the counter
      def reset_counter
        @counter = turn_count
      end

      # Function that gives the number of turn before the effect proc (including the current one)
      # @return [Integer]
      def turn_count
        return 4
      end
    end
  end
end