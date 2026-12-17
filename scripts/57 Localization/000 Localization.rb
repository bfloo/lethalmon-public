# Support of the Chinese and Korean translations: shared helpers.
#
# The text columns are `zh` and `ko` in every Data/Text/Dialogs/*.csv. Other files of this folder:
# - 001 CJK Fonts: Fusion Pixel replaces the Latin fonts while the texts are in Chinese or Korean
#   (it has every Hangul syllable)
# - 002 CJK Line Break: lines can break between two Chinese characters; Korean lines break between
#   words, like PSDK, but are measured as a whole
# - 003 Text Fallback: an empty (or missing) Chinese or Korean cell shows the English text
# - 004 Picture Language: pictures shown by their English name (*_en) use their *_zh / *_ko version
# - 005 Korean Particles: [VAR 1900(000x)] of the official Korean texts becomes 은/는, 이/가, 을/를…
#   chosen from the word before it (PSDK removed the code)
module Localization
  # Language code of the Chinese translation
  CHINESE = 'zh'
  # Language code of the Korean translation
  KOREAN = 'ko'
  # Languages that use the CJK fonts
  CJK_LANGUAGES = [CHINESE, KOREAN].freeze
  # Characters a line may break after: Han, kana, CJK punctuation, full-width forms
  CJK_CHAR = /[\p{Han}\p{Hiragana}\p{Katakana}　-〿＀-￯]/
  # Korean letters (syllables and jamo): Korean is written with spaces, lines break between words
  HANGUL_CHAR = /\p{Hangul}/
  # Characters that must not start a line: they stay with the character before them
  NO_LINE_START = '、。，．・：；？！ー…‥」』）〕］｝〉》】〙〗〟’”々!?.,;:)]}%'
  # Characters that must not end a line: they stay with the character after them
  NO_LINE_END = '「『（〔［｛〈《【〘〖〝‘“([{'

  module_function

  # Language of the texts currently loaded (the one shown on screen)
  # @return [String]
  def text_language
    Studio::Text.instance_variable_get(:@lang) || Configs.language.default_language_code
  end

  # Tell if the texts are shown in a language that uses the CJK fonts
  # @return [Boolean]
  def cjk?
    CJK_LANGUAGES.include?(text_language)
  end

  # Language to use for a resource that only exists in some languages
  # (Chinese and any language without its own version use the English one)
  # @param available [Array<String>] languages that have their own version
  # @param language [String] current language
  # @return [String]
  def resource_language(available, language = $options&.language || text_language)
    available.include?(language) ? language : 'en'
  end

  # UTF-8 version of a text (a string read as binary data has the ASCII-8BIT encoding,
  # and matching it with CJK_CHAR would raise Encoding::CompatibilityError)
  # @param text [String]
  # @return [String]
  def utf8(text)
    return text if text.encoding == Encoding::UTF_8

    copy = text.dup.force_encoding(Encoding::UTF_8)
    copy.valid_encoding? ? copy : text.encode(Encoding::UTF_8, invalid: :replace, undef: :replace)
  end

  # Tell if a text contains characters that are written without spaces
  # @param text [String]
  # @return [Boolean]
  def cjk_text?(text)
    return false unless text.is_a?(String)

    utf8_text = utf8(text)
    utf8_text.valid_encoding? && utf8_text.match?(CJK_CHAR)
  rescue EncodingError
    false
  end

  # Tell if a text is wrapped by this folder instead of PSDK: Chinese (breaks between characters) and
  # Korean (breaks between words like PSDK, but each line is measured as a whole: Fusion Pixel glyphs
  # measured one word at a time come out narrower than in a line)
  # @param text [String]
  # @return [Boolean]
  def wrapped_text?(text)
    return false unless text.is_a?(String)

    utf8_text = utf8(text)
    utf8_text.valid_encoding? && (utf8_text.match?(CJK_CHAR) || utf8_text.match?(HANGUL_CHAR))
  rescue EncodingError
    false
  end

  # Split a text into the smallest pieces that can be moved to the next line:
  # one piece per CJK character (with the punctuation that must stick to it),
  # whole words for the other scripts, and each space alone.
  # @param text [String]
  # @return [Array<String>]
  def line_break_pieces(text)
    pieces = []
    glue_next = false
    utf8(text).each_char do |char|
      if char == ' '
        pieces << char.dup
        glue_next = false
        next
      end
      last = pieces.last
      if last && last != ' ' && (glue_next || NO_LINE_START.include?(char) ||
                                 (!char.match?(CJK_CHAR) && !last[-1].match?(CJK_CHAR)))
        last << char
      else
        pieces << char.dup
      end
      glue_next = NO_LINE_END.include?(char)
    end
    pieces
  end
end
