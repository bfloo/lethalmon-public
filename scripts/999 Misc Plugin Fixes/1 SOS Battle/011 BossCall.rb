module Battle
  module Effects
    class Boss
      # Forced SOS call, independent of switch 910 and of the wild call/answer rolls: fires once,
      # deterministically, as soon as the boss reaches the bar threshold declared through
      # SOSBattles::BossCallRegistry.register. Never touches the wild SOS chain/EV bonus, since a
      # scripted boss reinforcement is fully specified by its own build block already.
      class BossCall < Boss
        def on_bar_break(handler, target, skill)
          config = SOSBattles::BossCallRegistry.config_for(@db_symbol)
          return log_error("SOS boss call #{@db_symbol} was never registered") unless config
          return unless bar_threshold_crossed?(target, config[:at_bars_remaining])
          return unless handler.logic.field_can_grow?(target.bank)

          # Marked before the build attempt: a raising build block loses this call for good, the
          # same way a raising SOSBattles::CallPools block loses just that one wild call.
          mark_triggered!
          creature = build_creature(config)
          return unless creature

          handler.logic.send(:enlist_creature, target.bank, target.party_id, creature)
          handler.scene.display_message_and_wait(call_message(target))
          battler = handler.logic.grow_field(target.bank, creature, target.party_id)
          force_mega_evolve(handler, battler) if config[:force_mega_evolve]
          force_weather(handler, config[:force_weather]) if config[:force_weather]
        end

        private

        # Mega Evolve the newly-arrived ally on the spot, with its animation, regardless of held item.
        # @param handler [Battle::Logic::DamageHandler]
        # @param battler [PFM::PokemonBattler, nil]
        def force_mega_evolve(handler, battler)
          return unless battler&.force_mega_evolve!

          handler.scene.visual.show_mega_animation(battler)
          battler.ability_effect.on_switch_event(handler.logic.switch_handler, battler, battler)
          handler.scene.display_message_and_wait(
            parse_text_with_pokemon(19, 1168, battler, PFM::Text::PKNAME[1] => battler.given_name)
          )
        end

        # Set the field weather the moment the ally lands, if the field allows it.
        # @param handler [Battle::Logic::DamageHandler]
        # @param weather [Symbol]
        def force_weather(handler, weather)
          weather_handler = handler.logic.weather_change_handler
          weather_handler.weather_change(weather) if weather_handler.weather_appliable?(weather)
        end

        # @param config [Hash]
        # @return [PFM::Pokemon, nil]
        def build_creature(config)
          config[:build].call
        rescue StandardError => e
          log_error("SOS boss call #{@db_symbol} could not build its reinforcement: #{e.message}")
          nil
        end

        # @param target [PFM::PokemonBattler]
        # @return [String]
        def call_message(target)
          parse_text(Battle::Logic::WildSOS::SOS_TEXT_FILE, Battle::Logic::WildSOS::CALL_MESSAGE_INDEX,
                      PFM::Text::PKNICK[0] => target.given_name)
        end
      end
    end
  end
end
