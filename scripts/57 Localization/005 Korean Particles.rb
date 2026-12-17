# Korean particles after a name inserted in a text.
#
# A Korean particle has two forms, chosen by the last sound of the word before it: 피카츄는 / 이상해씨는
# but 꼬부기는 / 리자몽은. The official Korean texts (and the ko column PSDK took from them) write the
# particle as a code right after the variable: [VAR PKNICK(0000)][VAR 1900(0001)] 쓰러졌다!
# PSDK removes every [VAR …] code left after its replacements, so the particle disappeared
# ("피카츄 쓰러졌다!"). Here the cleaning keeps the 1900 codes, then each one becomes the right form,
# from the character in front of it (once the names are in the text).
#
#   [VAR 1900(0001)] 은/는   [VAR 1900(0002)] 을/를   [VAR 1900(0003)] 이/가
#   [VAR 1900(0004)] 과/와   [VAR 1900(0005)] 으/–  (before 로: 으로/로)   [VAR 1900(0006)] 이/–  (이라/라, 이군요/군요)
#
# The translator writes the same codes after a name that changes ([VAR …], \N[1], [POKE], %s…).
# In front of a Latin letter or a symbol, the last sound is guessed (see final_consonant); when it cannot
# be guessed, both forms are written, as the official games do: 은(는).
module Localization
  module KoreanParticles
    # Particle code of the official Korean texts
    CODE = /\[VAR 1900\((\h{4})\)\]/
    # Particle => [form after a final consonant, form after a vowel]
    FORMS = {
      '0001' => %w[은 는], '0002' => %w[을 를], '0003' => %w[이 가], '0004' => %w[과 와],
      '0005' => ['으', ''], '0006' => ['이', '']
    }.freeze
    # Both forms, when the last sound is unknown
    UNKNOWN = { '0001' => '은(는)', '0002' => '을(를)', '0003' => '이(가)', '0004' => '과(와)',
                '0005' => '(으)', '0006' => '(이)' }.freeze
    # Final consonant ㄹ: 으로 becomes 로 after it (서울로, 물로)
    RIEUL = 8
    # Characters skipped to find the word: closing quotes and brackets (“몸통박치기”는)
    CLOSING = '”’"\'」』)）]］>》〉'
    # Korean reading of the digits: final consonant (0 = none) of 영 일 이 삼 사 오 육 칠 팔 구
    DIGIT_FINAL = [21, 8, 0, 16, 0, 0, 1, 8, 8, 0].freeze

    module_function

    # @param text [String]
    # @return [String] the text with the particles written (same object, changed in place)
    def resolve!(text)
      return text unless text.is_a?(String) && text.include?('[VAR 1900(')

      text.gsub!(CODE) do
        code = Regexp.last_match(1)
        forms = FORMS[code]
        next '' unless forms

        final = final_consonant(Regexp.last_match.pre_match)
        if final.nil?
          UNKNOWN[code]
        elsif code == '0005'
          final.zero? || final == RIEUL ? forms[1] : forms[0]
        else
          final.zero? ? forms[1] : forms[0]
        end
      end
      text
    end

    # Final consonant of the last word of a text
    # @param before [String] text in front of the particle
    # @return [Integer, nil] index of the final consonant (0 = ends with a vowel), nil if unknown
    def final_consonant(before)
      return nil if before.match?(/\[VAR [^\]]*\]\z/) # name not replaced (yet): nothing to read

      char = before.each_char.reverse_each.find { |c| !CLOSING.include?(c) }
      return nil unless char

      code = char.ord
      return (code - 0xAC00) % 28 if code.between?(0xAC00, 0xD7A3)
      return DIGIT_FINAL[char.to_i] if char.match?(/[0-9]/)

      latin_final(before)
    end

    # Last sound of a word written in Latin letters, as Koreans read it (Bob → 밥, Leo → 레오, Max → 맥스):
    # a word ending with m, n, l, ng, or a "hard" k / p / t / b / d / g after a vowel has a final consonant
    # @param before [String]
    # @return [Integer, nil]
    def latin_final(before)
      word = before[/[A-Za-z]+[^A-Za-z]*\z/]&.[](/[A-Za-z]+/)&.downcase
      return nil unless word

      return 21 if word.end_with?('ng')
      return 8 if word.end_with?('l')
      return 16 if word.end_with?('m')
      return 4 if word.end_with?('n')
      return 1 if word.match?(/[aeiou][kcgbpdt]\z/)

      0
    end
  end
end

module PFM
  module Text
    # Keep the particle codes when PSDK cleans the [VAR …] codes left in a text
    remove_const(:KAPHOTICS_Clean)
    KAPHOTICS_Clean = /\[VAR (?!1900\()[^\]]+\]/

    module KoreanParticleParse
      # Texts read with parse / parse_with_pokemon (battle messages…): names are already in place
      def parse_rest_of_thing(text)
        super
        Localization::KoreanParticles.resolve!(text)
      end

      # Messages, choices and zone names: names are in place once PSDK has replaced its variables
      def parse_string_for_messages(text)
        Localization::KoreanParticles.resolve!(super)
      end
    end
    singleton_class.prepend(KoreanParticleParse)
  end
end
