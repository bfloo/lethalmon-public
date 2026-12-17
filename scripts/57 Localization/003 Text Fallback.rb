# PSDK shows an empty text when the cell of the current language is empty, and the first known column
# (often French) when the CSV has no column for it. For Chinese and Korean, both cases show the English
# text instead, so a partly translated game stays playable. Applies when the texts are read from the CSV (dev) and when
# they are compiled into .dat files (launch after a CSV change, and release build, which loads the project scripts).
module Studio
  module Text
    module LanguageFallback
      # Language => language shown when its text is missing
      FALLBACK_LANGUAGE = { Localization::CHINESE => 'en', Localization::KOREAN => 'en' }.freeze

      # @param rows [Array<Array<String>>] the CSV rows (header included)
      # @param lang_index [Integer]
      # @return [Array<String>]
      def build_dialog_from_csv_rows(rows, lang_index)
        texts = super
        header = rows.first.map { |cell| cell.to_s.strip.downcase }
        fallback_index = header.index(FALLBACK_LANGUAGE[header[lang_index]])
        return texts unless fallback_index

        texts.each_with_index.map do |text, index|
          text.empty? ? rows[index + 1][fallback_index].to_s.gsub('\nl', "\n") : text
        end
      end

      # @param file_id [Integer]
      # @return [Boolean]
      def try2get_csv_dialog(file_id)
        fallback = FALLBACK_LANGUAGE[@lang]
        filename = format('Data/Text/Dialogs/%<file_id>d.csv', file_id: file_id)
        return super unless fallback && File.exist?(filename)

        rows = CSV.read(filename)
        header = rows.first.map { |cell| cell.to_s.strip.downcase }
        fallback_index = header.index(fallback)
        return super if header.include?(@lang) || !fallback_index

        @dialogs[file_id] = build_dialog_from_csv_rows(rows, fallback_index)
        return true
      end

      # Also write <id>.zh.dat for the CSV files that have no zh column yet
      # @param filename [String] name of the csv file (current directory: Data/Text/Dialogs)
      def compile_csv(filename)
        super
        FALLBACK_LANGUAGE.each do |lang, fallback|
          next unless Available_Langs.include?(lang)

          rows = CSV.read(filename)
          header = rows.first.map { |cell| cell.to_s.strip.downcase }
          fallback_index = header.index(fallback)
          next if header.include?(lang) || !fallback_index

          save_data(build_dialog_from_csv_rows(rows, fallback_index), format('%<id>d.%<lang>s.dat', id: filename.to_i, lang: lang))
        end
      end
    end
    singleton_class.prepend(LanguageFallback)
  end
end
