# Color-blind friendly palettes for the battle HP bar and the stat stage markers
# (Battle Info Stats panel), selected through the "Barre de PV" / "Marqueurs stats" options.
#
# Every palette except 'classic' is generated in memory from the color tables below, so adding
# a palette only means adding one line here (plus its name in Data/Text/Dialogs/24.csv and in
# 104 Colorblind_Options.rb). 'classic' keeps the original PNG files untouched.
#
# The non-classic HP palettes were checked with the Machado 2009 color-blindness simulation:
# their 3 levels stay clearly distinct (CIELAB distance >= 44) for protanopia, deuteranopia and
# tritanopia, against 22 for the classic green/red under deuteranopia. The critical HP level is
# also hatched so it never relies on color alone.
# The stat markers add a shape (up/down triangle) so a raised stat never relies on color alone.
module ColorblindPalettes
  # HP bar palettes: color of the high (>= 50%), mid (>= 1/6) and low HP levels
  HP_BAR_PALETTES = {
    'classic' => nil,
    # Mint rather than blue: a blue full bar blends into the player battle bar frame (4D5CFA).
    # Mint keeps a 3.9:1 contrast with it and 2.6:1 with the enemy red frame (F65152).
    'mint' => { high: 'A3F5BE', mid: 'FFD21E', low: 'E8263C' },
    'cyan' => { high: '1FD8E0', mid: 'FDE30E', low: 'E8263C' },
    # Light lavender: a saturated violet blends into the player frame (1.3:1), this one keeps 2.6:1
    'lavender' => { high: 'CBB0FF', mid: 'F0A000', low: 'D81E4A' },
    'white' => { high: 'F8F8F8', mid: 'FFB000', low: 'FF3B5C' },
    # Softer alternative to white; darker low red so it stays apart from the gray under protanopia
    'light_gray' => { high: 'C8CCD4', mid: 'FFB000', low: 'D81E4A' }
  }.freeze
  # Empty part of the HP bar in non-classic palettes (darker than the classic gray so every
  # level keeps a contrast ratio >= 3:1 with it)
  HP_BAR_BACKGROUND = { shade: '18181C', fill: '26262B' }.freeze
  # HP level shown by each of the 6 bar states (UI::Bar picks the state with (rate * 6).to_i)
  HP_BAR_STATE_LEVELS = %i[low mid mid high high high].freeze
  # Brightness factor of the top shade row of each HP state
  HP_BAR_SHADE_FACTOR = 0.8
  # Brightness factor of the hatching drawn on the low HP state
  HP_BAR_HATCH_FACTOR = 0.55

  # Stat marker palettes: color of the raised / lowered markers (nil = original PNG files)
  STAT_MARKER_PALETTES = {
    'classic' => nil,
    'blue_orange' => { up: '0072B2', down: 'D55E00' },
    'classic_shapes' => { up: '40AB23', down: 'FF0000' },
    'monochrome' => { up: '202020', down: '202020' }
  }.freeze
  # 8x8 raised marker shape ('#' = colored pixel), centered like the original 4x4 squares
  STAT_MARKER_UP_SHAPE = %w[
    ........
    ........
    ...##...
    ..####..
    .######.
    ########
    ........
    ........
  ].freeze
  # Marker shapes by type (the lowered marker is the raised one upside down)
  STAT_MARKER_SHAPES = { up: STAT_MARKER_UP_SHAPE, down: STAT_MARKER_UP_SHAPE.reverse.freeze }.freeze

  module_function

  # Current HP bar palette name
  # @return [String]
  def hp_bar_palette
    return $options&.hp_bar_palette || 'classic'
  end

  # Current stat marker palette name
  # @return [String]
  def stat_marker_palette
    return $options&.stat_marker_palette || 'classic'
  end

  # Texture of the battle HP bar for the current palette (same layout as battle/bars_hp.png)
  # @return [Texture]
  def hp_bar_texture
    palette = hp_bar_palette
    colors = HP_BAR_PALETTES[palette]
    return RPG::Cache.interface('battle/bars_hp') unless colors

    return cached_texture(:"hp_#{palette}") { build_hp_bar_texture(colors) }
  end

  # Texture of a stat marker for the current palette
  # @param type [Symbol] :up or :down
  # @return [Texture, nil] nil when the original PNG file should be used
  def stat_marker_texture(type)
    palette = stat_marker_palette
    color = STAT_MARKER_PALETTES[palette]&.dig(type)
    return nil unless color

    return cached_texture(:"marker_#{palette}_#{type}") { build_stat_marker_texture(STAT_MARKER_SHAPES[type], color) }
  end

  # Build the HP bar texture: background rows, then the 6 states from lowest to highest
  # @param colors [Hash{Symbol => String}]
  # @return [Texture]
  def build_hp_bar_texture(colors)
    width, state_height = hp_bar_size
    return build_texture(width, state_height * (HP_BAR_STATE_LEVELS.size + 1)) do |image|
      draw_hp_rows(image, 0, color(HP_BAR_BACKGROUND[:shade]), color(HP_BAR_BACKGROUND[:fill]))
      HP_BAR_STATE_LEVELS.each_with_index do |level, index|
        y = state_height * (index + 1)
        fill = color(colors[level])
        draw_hp_rows(image, y, darken(fill, HP_BAR_SHADE_FACTOR), fill)
        draw_hp_hatching(image, y, darken(fill, HP_BAR_HATCH_FACTOR)) if level == :low
      end
    end
  end

  # Width and height of one HP bar state (1 shade row + fill rows, like battle/bars_hp.png).
  # Read at call time: scripts/50 UI redefines BattleUI::InfoBar::HP_BAR_INFO after this file is loaded.
  # @return [Array<Integer>]
  def hp_bar_size
    return BattleUI::InfoBar::HP_BAR_INFO.first(2)
  end

  # Draw one HP bar state: a shade row followed by fill rows
  # @param image [Image]
  # @param y [Integer]
  # @param shade [Color]
  # @param fill [Color]
  def draw_hp_rows(image, y, shade, fill)
    width, state_height = hp_bar_size
    image.fill_rect(0, y, width, 1, shade)
    image.fill_rect(0, y + 1, width, state_height - 1, fill)
  end

  # Draw diagonal stripes (2px wide) over an HP bar state
  # @param image [Image]
  # @param y [Integer]
  # @param hatch [Color]
  def draw_hp_hatching(image, y, hatch)
    width, state_height = hp_bar_size
    state_height.times do |row|
      width.times do |x|
        image.set_pixel(x, y + row, hatch) if (x + row) % 4 < 2
      end
    end
  end

  # Build a stat marker texture from its shape
  # @param shape [Array<String>]
  # @param hex [String]
  # @return [Texture]
  def build_stat_marker_texture(shape, hex)
    marker_color = color(hex)
    return build_texture(shape.first.size, shape.size) do |image|
      shape.each_with_index do |line, y|
        line.each_char.with_index { |char, x| image.set_pixel(x, y, marker_color) if char == '#' }
      end
    end
  end

  # Draw on a transparent image and convert it to a texture
  # @param width [Integer]
  # @param height [Integer]
  # @yieldparam image [Image]
  # @return [Texture]
  def build_texture(width, height)
    image = Image.new(width, height)
    yield(image)
    texture = Texture.new(width, height)
    image.copy_to_bitmap(texture)
    image.dispose
    return texture
  end

  # Generated textures are kept for the whole session (they only weight a few bytes)
  # @param key [Symbol]
  # @return [Texture]
  def cached_texture(key)
    @textures ||= {}
    texture = @textures[key]
    return texture if texture && !texture.disposed?

    return @textures[key] = yield
  end

  # @param hex [String] 'RRGGBB'
  # @return [Color]
  def color(hex)
    return Color.new(hex[0, 2].to_i(16), hex[2, 2].to_i(16), hex[4, 2].to_i(16))
  end

  # @param base [Color]
  # @param factor [Float]
  # @return [Color]
  def darken(base, factor)
    return Color.new((base.red * factor).round, (base.green * factor).round, (base.blue * factor).round)
  end
end
