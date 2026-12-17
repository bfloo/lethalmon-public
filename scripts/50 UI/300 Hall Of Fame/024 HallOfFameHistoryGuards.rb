module PFM
  class Hall_of_Fame
    module HistoryRegisterGuard
      def register_victory(mode = :league, trainer_battler: nil)
        return if trainer_battler.nil?

        super
      end
    end

    prepend HistoryRegisterGuard
  end
end

module UI
  module Hall_of_Fame
    module TrainerInfosTextBoxHistoryOffset
      def initialize(*args)
        @hall_of_fame_history_text_window_offset_enabled = GamePlay::HallOfFameHistory.text_window_offset_enabled
        super
      end

      def initial_coordinates
        x, y = super
        return [x, y] unless @hall_of_fame_history_text_window_offset_enabled

        [x, y - 16]
      end

      def y_final
        value = super
        return value unless @hall_of_fame_history_text_window_offset_enabled

        value - 16
      end

      def play_time_coordinates
        return super unless @hall_of_fame_history_text_window_offset_enabled

        [168, 5, 90, 16]
      end
    end

    Trainer_Infos_Text_Box.prepend(TrainerInfosTextBoxHistoryOffset)
  end
end
