#######################################################################
# Hall of Fame History
#
# Author : Raty
# License : MIT
#
# Commands:
#   hall_of_fame_last
#   hall_of_fame_history
#
# Navigation in hall_of_fame_history:
#   left  = newer victory
#   right = older victory
#
# This file holds the scene lifecycle (module GamePlay::HallOfFameHistory) and its
# Hall_of_Fame.prepend call. It MUST keep the "001" prefix and load before
# "001 Initialize.rb" (HallOfFameRegisterVictory), since the prepend order between
# the two determines their position in the method resolution order.
#
# The rest of the module is split across:
#   003 HallOfFameHistoryDisplay.rb  - applying a victory's data to the sprites
#   004 HallOfFameHistoryFormat.rb   - date formatting / localized button texts
#   007 HallOfFameHistoryControls.rb - navigation buttons, counter, inputs
#   024 HallOfFameHistoryGuards.rb   - prepends that must load after their target classes
#   030 HallOfFameHistoryCommands.rb - hall_of_fame_last / hall_of_fame_history entry points
#######################################################################

module GamePlay
  module HallOfFameHistory
    class << self
      attr_accessor :open_mode, :victories, :selected_victory
      attr_accessor :skip_next_registration, :text_window_offset_enabled
    end

    def self.history
      local = PFM.game_state.hall_of_fame&.player_victory || []
      GlobalHallOfFame.merged_history(local)
    end

    def self.sorted_history
      history.compact.sort_by { |entry| -entry_date_sort_value(entry) }
    end

    def self.latest_victory
      sorted_history.first
    end

    def self.entry_value(entry, key)
      return nil unless entry

      entry[key] || entry[key.to_s]
    end

    def self.entry_date_sort_value(entry)
      entry_date = entry_value(entry, :entry_date)
      return entry_date.to_i if entry_date.respond_to?(:to_i)

      0
    end

    def self.prepare_open(mode, victories: nil, selected_victory: nil)
      self.open_mode = mode
      self.victories = victories
      self.selected_victory = selected_victory
    end

    def self.clear_open_request
      self.open_mode = nil
      self.victories = nil
      self.selected_victory = nil
    end

    def initialize(filename_bgm = DEFAULT_BGM, context_of_victory = :league)
      @hall_of_fame_history_mode = HallOfFameHistory.open_mode
      @hall_of_fame_history_victories = HallOfFameHistory.victories
      @hall_of_fame_history_selected_victory = HallOfFameHistory.selected_victory
      HallOfFameHistory.clear_open_request

      if hall_of_fame_history_replay_mode?
        @hall_of_fame_history_original_actors = $actors
        $actors = hall_of_fame_history_display_team
      end

      HallOfFameHistory.skip_next_registration = hall_of_fame_history_replay_mode?
      super
    ensure
      HallOfFameHistory.skip_next_registration = false
    end

    def create_graphics
      HallOfFameHistory.text_window_offset_enabled = hall_of_fame_history_navigation_mode?
      super

      if hall_of_fame_history_last_mode?
        setup_hall_of_fame_history_final
      elsif hall_of_fame_history_navigation_mode?
        create_hall_of_fame_history_controls
        setup_hall_of_fame_history_navigation
        refresh_hall_of_fame_history_controls
      end
    ensure
      HallOfFameHistory.text_window_offset_enabled = false
    end

    def update_graphics
      super
      refresh_hall_of_fame_history_controls if hall_of_fame_history_navigation_active?
    end

    def update_inputs
      return false if hall_of_fame_history_navigation_active? && handle_hall_of_fame_history_navigation_input

      super
    end

    def update_mouse(_moved)
      return unless hall_of_fame_history_navigation_mode?

      update_mouse_ctrl_buttons(@hall_of_fame_history_buttons, hall_of_fame_history_mouse_actions)
      return false
    end

    def dispose
      dispose_hall_of_fame_history_controls
      super
    ensure
      $actors = @hall_of_fame_history_original_actors if @hall_of_fame_history_original_actors
    end

    private

    def hall_of_fame_history_replay_mode?
      hall_of_fame_history_last_mode? || hall_of_fame_history_navigation_mode?
    end

    def hall_of_fame_history_last_mode?
      @hall_of_fame_history_mode == :last
    end

    def hall_of_fame_history_navigation_mode?
      @hall_of_fame_history_mode == :history
    end

    def hall_of_fame_history_display_team
      team = HallOfFameHistory.entry_value(@hall_of_fame_history_selected_victory, :team)
      team ||= HallOfFameHistory.entry_value(@hall_of_fame_history_victories&.first, :team)
      team || @hall_of_fame_history_original_actors || []
    end

    def setup_hall_of_fame_history_navigation
      @hall_of_fame_history_index = 0
      @hall_of_fame_history_selected_victory = current_hall_of_fame_history_victory
      setup_hall_of_fame_history_final
      apply_current_hall_of_fame_history_victory
    end

    def apply_current_hall_of_fame_history_victory
      victory = current_hall_of_fame_history_victory
      return unless victory

      @hall_of_fame_history_selected_victory = victory
      apply_hall_of_fame_history_team(HallOfFameHistory.entry_value(victory, :team) || [])
      apply_hall_of_fame_history_trainer_battler(victory)
      apply_hall_of_fame_history_texts(show_entry_date: true)
      refresh_hall_of_fame_history_controls
    end
  end

  Hall_of_Fame.prepend(HallOfFameHistory)
end
