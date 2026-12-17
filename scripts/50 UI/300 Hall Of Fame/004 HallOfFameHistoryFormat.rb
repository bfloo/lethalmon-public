module GamePlay
  module HallOfFameHistory
    # File id of Data/Text/Dialogs/84.csv, holding the Hall of Fame History UI texts
    HALL_OF_FAME_TEXT_FILE_ID = 84

    private

    # @param game_mod [Symbol, String, nil] a canonical difficulty key (GlobalHallOfFame::DIFFICULTY_TEXT_IDS),
    #   or a legacy pre-translated string (victories registered before difficulty keys existed)
    # @return [String]
    def hall_of_fame_history_difficulty_text(game_mod)
      return GlobalHallOfFame.difficulty_text(game_mod) if GlobalHallOfFame::DIFFICULTY_TEXT_IDS.key?(game_mod)

      return game_mod.to_s unless game_mod.nil? || game_mod.to_s.empty?

      return text_get(25, 27)
    end

    def format_hall_of_fame_history_entry_date(entry_date)
      return '' unless entry_date.respond_to?(:strftime)

      case hall_of_fame_history_date_language
      when :en
        entry_date.strftime('%I:%M %p %m/%d/%y').sub(/\A0/, '')
      when :zh
        entry_date.strftime('%Y/%m/%d %H:%M')
      else
        entry_date.strftime('%H:%M %d/%m/%y')
      end
    end

    def hall_of_fame_previous_button_text
      ext_text(HALL_OF_FAME_TEXT_FILE_ID, 0)
    end

    def hall_of_fame_next_button_text
      ext_text(HALL_OF_FAME_TEXT_FILE_ID, 1)
    end

    # @return [Symbol] the language used to pick a date format (:en, :it, :zh or :fr as default)
    def hall_of_fame_history_date_language
      case $options&.language
      when 'en' then :en
      when 'it' then :it
      when 'zh' then :zh
      else :fr
      end
    end
  end
end
