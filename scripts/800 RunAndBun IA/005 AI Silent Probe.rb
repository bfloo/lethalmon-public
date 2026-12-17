module Battle
  module AI
    # Evaluate battle hooks without visible or lasting side effect (messages, ability bars, heals, stat & status changes)
    #
    # How to use:
    #   SilentProbe.run { effect.on_move_prevention_target(user, target, move) }
    module SilentProbe
      @depth = 0

      class << self
        # Tell if a probe is running
        # @return [Boolean]
        def active?
          @depth > 0
        end

        # Run the block with every side effect sink muted
        def run
          @depth += 1
          yield
        ensure
          @depth -= 1
        end

        # Mute some methods of a class while a probe is running
        # @param klass [Class]
        # @param methods [Array<Symbol>]
        # @param result [Object] value returned by the muted methods
        def mute(klass, *methods, result: nil)
          klass.prepend(
            Module.new do
              methods.each do |name|
                define_method(name) do |*args, **kwargs, &block|
                  SilentProbe.active? ? result : super(*args, **kwargs, &block)
                end
              end
            end
          )
        end
      end

      # Soundproof, Bulletproof and Overcoat return `show_ability(target) && true`: a muted show_ability must stay truthy
      mute Battle::Visual, :show_ability, result: true
      mute Battle::Visual, :wait_for_animation, :show_switch_form_animation
      mute Battle::Scene, :display_message_and_wait, :display_message, result: 0
      mute Battle::Logic::DamageHandler, :heal, :damage_change
      mute Battle::Logic::StatChangeHandler, :stat_change_with_process
      # Baneful Bunker and Burning Bulwark call status_change directly
      mute Battle::Logic::StatusChangeHandler, :status_change_with_process, :status_change
    end
  end
end
