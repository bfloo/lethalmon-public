module Battle
  class Scene
    # Call the dungeon_timer_expired Battle Event (once) when the dungeon timer reaches 0 during the battle
    # @note Checked where the battle can stop without breaking a menu: start of the action choice, opening of the bag
    #   (the timer is paused inside the bag) and before each action of the turn
    # @example Data/Events/Battle/00064 DJ28_Celebi.rb
    #   Battle::Scene.register_event(:dungeon_timer_expired) { |scene| scene.wild_foes_flee('51, 62') }
    module DungeonTimerExpiredEvent
      # Make all the alive foes flee and end the battle
      # @param message [String] message shown once they left
      def wild_foes_flee(message)
        @logic.actions.clear
        @logic.alive_battlers(1).each { |battler| @visual.battler_sprite(battler.bank, battler.position).flee_animation }
        @visual.wait_for_animation
        @message_window.wait_input = true
        display_message_and_wait(message)
        @logic.battle_result = 1 # 3 would play the victory BGM
        @next_update = :battle_end
      end

      private

      def player_action_choice
        return call_dungeon_timer_expired_event if dungeon_timer_expired_event?

        super
      end

      def item_choice
        return call_dungeon_timer_expired_event if dungeon_timer_expired_event?

        super
      end

      def update_battle_phase
        return call_dungeon_timer_expired_event if dungeon_timer_expired_event? && @logic.can_battle_continue?

        super
      end

      # Tell if the dungeon_timer_expired event should be called
      # @return [Boolean]
      def dungeon_timer_expired_event?
        return @battle_events.key?(:dungeon_timer_expired) && DungeonTimer.expired?
      end

      # Call the dungeon_timer_expired event and forget it
      def call_dungeon_timer_expired_event
        call_event(:dungeon_timer_expired)
        @battle_events.delete(:dungeon_timer_expired)
      end
    end

    prepend DungeonTimerExpiredEvent
  end
end
