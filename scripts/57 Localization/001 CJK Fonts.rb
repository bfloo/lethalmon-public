# Chinese fonts: PokemonDS and PowerGreenSmall have no Chinese characters, so while the texts are
# in Chinese every new Text uses Fusion Pixel instead (OFL licence, Fonts/FusionPixel-LICENSES.txt).
#
# The fonts are loaded at start, with the other fonts: LiteRGSS crashes (segmentation fault on the
# next Graphics.update) when a font is loaded while Texts already exist. Changing the language in the
# options works without restarting (texts created after the change use the new font).
# They are only loaded when Data/configs/language_config.json offers Chinese or Korean: the regular
# version does not (dev), the Chinese version does (its own git branch).
# Korean uses the same fonts: the zh_hans Fusion Pixel files have all 11,172 Hangul syllables.
# To switch to Traditional Chinese, replace the two .ttf files by their zh_hant version.
module Localization
  # LiteRGSS ids 0-35 hold the text colours of graphics/windowskins/_colors.png: stay clear of them
  # Font files loaded for the CJK languages: font id => [file, default size, line height]
  CJK_FONTS = {
    40 => ['Fonts/FusionPixel12.ttf', 12, 16],
    42 => ['Fonts/FusionPixel10.ttf', 10, 13]
  }.freeze
  # Extra sizes without a font of their own: size id => [size, line height]
  CJK_SIZES = { 41 => [24, 32] }.freeze
  # Font of the project => CJK font (Unown, font 5, keeps its glyphs)
  CJK_FONT_OF = { 0 => 40, 1 => 40, 20 => 42 }.freeze
  # Size of the project (fonts and alt sizes of texts_config.json) => CJK size
  # 0: PokemonDS 13, 1: PokemonDS 26, 2: alt 22, 3: alt 13, 20: PowerGreenSmall 11
  CJK_SIZE_OF = { 0 => 40, 1 => 41, 2 => 41, 3 => 40, 20 => 42 }.freeze

  @cjk_fonts_loaded = false

  module_function

  # Load the CJK fonts (Graphics.on_start only: never once a Text exists)
  # @return [Boolean] if the fonts are usable
  def load_cjk_fonts
    return false unless Configs.language.choosable_language_code.any? { |code| CJK_LANGUAGES.include?(code) }

    unless CJK_FONTS.all? { |_, (file, *)| File.exist?(file) }
      log_error('CJK fonts missing in Fonts/: Chinese and Korean texts will not be displayed correctly')
      return false
    end
    CJK_FONTS.each do |id, (file, size, line_height)|
      LiteRGSS::Fonts.load_font(id, file)
      LiteRGSS::Fonts.set_default_size(id, size)
      LiteRGSS::Fonts.load_line_height(id, line_height)
    end
    CJK_SIZES.each do |id, (size, line_height)|
      LiteRGSS::Fonts.set_default_size(id, size)
      LiteRGSS::Fonts.load_line_height(id, line_height)
    end
    @cjk_fonts_loaded = true
  end

  # Tell if the Texts created now use Fusion Pixel instead of the project fonts
  # @return [Boolean]
  def cjk_fonts?
    @cjk_fonts_loaded && cjk?
  end

  # Text arguments for a CJK font, or nil to keep the project font
  # @param args [Array] arguments of Text.new (font_id, viewport, x, y, width, height, str, align, outlinesize, color_id, size_id)
  # @return [Array, nil]
  def cjk_text_arguments(args)
    return nil if args.size < 7 || !cjk?

    font_id = args[0]
    cjk_font = CJK_FONT_OF[font_id]
    return nil unless cjk_font && @cjk_fonts_loaded

    align, outline_size, color_id, size_id = args[7, 4]
    # A Text takes its default colours from its font id: keep the colours of the project font
    [cjk_font, *args[1, 6], align || 0, outline_size, color_id || font_id, CJK_SIZE_OF[size_id || font_id] || cjk_font]
  end

  # Font of the small texts (Fusion Pixel 10)
  CJK_SMALL_FONT = 42
  # Fusion Pixel 10 has fewer characters than Fusion Pixel 12: simplified characters of the texts
  # missing from it => traditional variant it draws (Rowlet showed 木木□ on the battle bar).
  # Check again after a new import of the translation: ruby cmap check of FusionPixel10.ttf against
  # the zh column of every Data/Text/Dialogs CSV.
  CJK_SMALL_FONT_VARIANTS = {
    '枭' => '梟', # Rowlet, Dartrix, Decidueye, Decidium Z
    '黾' => '黽', # Surskit's category
    '钺' => '鉞', # Gallade's category
    '赝' => '贗'
  }.freeze
  CJK_SMALL_FONT_MISSING = Regexp.union(CJK_SMALL_FONT_VARIANTS.keys)

  # Text with the characters missing from Fusion Pixel 10 replaced by their variant
  # @param str [String]
  # @return [String]
  def cjk_small_font_text(str)
    return str unless str.is_a?(String) && str.match?(CJK_SMALL_FONT_MISSING)

    str.gsub(CJK_SMALL_FONT_MISSING, CJK_SMALL_FONT_VARIANTS)
  end

  # Use the CJK font for every Text created while the texts are in Chinese
  module CJKTextFont
    def initialize(*args)
      cjk_args = Localization.cjk_text_arguments(args)
      return super unless cjk_args

      if cjk_args[0] == CJK_SMALL_FONT
        @cjk_small_font = true
        cjk_args[6] = Localization.cjk_small_font_text(cjk_args[6])
      end
      super(*cjk_args)
    end

    def text=(value)
      super(@cjk_small_font ? Localization.cjk_small_font_text(value) : value)
    end
  end
end

LiteRGSS::Text.prepend(Localization::CJKTextFont)

# to_pokemon_number swaps the digits for box-drawing characters (│┤╡╢╖…) that PokemonDS draws as its
# small digits. Fusion Pixel draws the real box-drawing characters (levels and damage numbers showed
# ╖ for 7): plain digits while the CJK fonts are used.
module Localization
  module CJKPokemonNumber
    def to_pokemon_number
      return self if Localization.cjk_fonts?

      super
    end
  end
end

String.prepend(Localization::CJKPokemonNumber)

module PFM
  class Pokemon
    # Level shown on the battle info bars: "Lv.5" in Chinese (asked by the translator; the bars have
    # no "Lv" of their own), the PokemonDS digits otherwise. "Lv.100" is 31 px wide in Fusion Pixel 12
    # and fits before the right edge of the screen on the player's bar.
    # @return [String]
    def level_battle_text
      return "Lv.#{@level}" if Localization.cjk_fonts?

      level_pokemon_number
    end
  end
end

# Runs after the fonts of texts_config.json (PSDK registers its block first), before any Text exists
if Graphics.instance_variable_get(:@window)
  log_error('Chinese fonts not loaded: the game window was created before scripts/57 Localization')
else
  Graphics.on_start { Localization.load_cjk_fonts }
end
