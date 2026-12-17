# Module for LethalUtil
# This module provides utility methods for handling sprites and random number generation.
# It includes methods to generate random numbers, retrieve sprites based on creature attributes,
# and construct sprite file paths.
module LethalUtil
  # Size of the sprites drawn for the starter machine (graphics/interface/starter/front and front_s)
  MACHINE_SPRITE_SIZE = 96
  # Color treatment of the starter machine sprites, measured on the drawn ones (desaturated then darkened):
  # each channel = MACHINE_SPRITE_SELF * channel + MACHINE_SPRITE_LUMINANCE * luminance
  MACHINE_SPRITE_SELF = 0.36
  MACHINE_SPRITE_LUMINANCE = 0.257

  module_function

  # Generates a random number between min and max (inclusive).
  #
  # @param min [Integer] The minimum value.
  # @param max [Integer] The maximum value.
  # @return [Integer] A random number between min and max.
  def random_range(min, max)
    rand(max - min + 1) + min
  end

  # Retrieves the appropriate sprite for a given creature.
  #
  # This method constructs possible sprite file paths based on the creature's
  # attributes (using helper methods for folder, prefix, and suffixes). It checks
  # each constructed path to see if the corresponding sprite exists in the cache.
  # If a matching sprite is found, it is returned. If none are found (e.g. a creature drawn by the Randomizer),
  # the sprite is made from the battle front sprite with the treatment of the machine.
  #
  # @param creature [Object] The creature for which to retrieve the sprite.
  # @return [Texture] The sprite texture for the creature.
  def call_sprite(creature)
    folder = sprite_folder(creature)
    prefix = sprite_prefix(creature)

    each_possible_suffix(creature).each do |suffix|
      path = sprite_path(folder, prefix, suffix)
      return RPG::Cache.interface(path, 0) if RPG::Cache.interface_exist?(path)
    end

    return machine_sprite_from_battler(creature)
  end

  # Sprite of the starter machine made from the first frame of the battle front sprite: the creature is centered in
  # the frame and receives the color treatment of the drawn sprites. Built once per look of the creature.
  # @param creature [PFM::Pokemon]
  # @return [Texture]
  def machine_sprite_from_battler(creature)
    key = "#{sprite_folder(creature)}/#{sprite_prefix(creature)}_#{creature.form}#{'f' if creature.female?}"
    @machine_sprites ||= {}
    cached = @machine_sprites[key]
    return cached if cached && !cached.disposed?

    frame = battler_first_frame(creature)
    texture = machine_treatment(frame)
    frame.dispose
    return @machine_sprites[key] = texture
  end

  # First frame of the battle front sprite (animated or not)
  # @param creature [PFM::Pokemon]
  # @return [Image]
  def battler_first_frame(creature)
    gif = creature.gif_face
    return Image.new(creature.battler_face.to_png, true) unless gif

    texture = Texture.new(gif.width, gif.height)
    # The first update decodes the first frame into the texture (a draw alone leaves it empty)
    gif.update(texture)
    image = Image.new(texture.to_png, true)
    texture.dispose
    return image
  end

  # Center the visible part of a frame in a sprite of the machine size and apply the color treatment
  # @param frame [Image]
  # @return [Texture]
  def machine_treatment(frame)
    min_x, min_y, max_x, max_y = opaque_bounds(frame)
    width = [MACHINE_SPRITE_SIZE, max_x - min_x + 1].max
    height = [MACHINE_SPRITE_SIZE, max_y - min_y + 1].max
    offset_x = (width - (max_x - min_x + 1)) / 2 - min_x
    offset_y = (height - (max_y - min_y + 1)) / 2 - min_y

    image = Image.new(width, height)
    (min_y..max_y).each do |y|
      (min_x..max_x).each do |x|
        color = frame.get_pixel(x, y)
        next if color.alpha == 0

        image.set_pixel(x + offset_x, y + offset_y, machine_color(color))
      end
    end
    texture = Texture.new(width, height)
    image.copy_to_bitmap(texture)
    image.dispose
    return texture
  end

  # Bounds of the visible pixels of a frame (the whole frame if nothing is visible)
  # @param frame [Image]
  # @return [Array(Integer, Integer, Integer, Integer)] min x, min y, max x, max y
  def opaque_bounds(frame)
    xs = []
    ys = []
    frame.height.times do |y|
      frame.width.times do |x|
        next if frame.get_pixel_alpha(x, y) == 0

        xs << x
        ys << y
      end
    end
    return [0, 0, frame.width - 1, frame.height - 1] if xs.empty?

    return [xs.min, ys.min, xs.max, ys.max]
  end

  # Color of a pixel once treated like the drawn sprites of the machine
  # @param color [Color]
  # @return [Color]
  def machine_color(color)
    luminance = 0.299 * color.red + 0.587 * color.green + 0.114 * color.blue
    channels = [color.red, color.green, color.blue].map do |channel|
      (MACHINE_SPRITE_SELF * channel + MACHINE_SPRITE_LUMINANCE * luminance).round.clamp(0, 255)
    end
    return Color.new(*channels, color.alpha)
  end

  # Returns the folder name for a creature's sprite based on its shiny status.
  #
  # @param creature [Object] The creature object, expected to respond to `shiny?`.
  # @return [String] 'front_s' if the creature is shiny, otherwise 'front'.
  def sprite_folder(creature)
    creature.shiny? ? 'front_s' : 'front'
  end

  # Returns a zero-padded string representation of the creature's ID.
  #
  # @param creature [Object] An object that responds to `id`.
  # @return [String] The creature's ID as a 4-character string, padded with leading zeros if necessary.
  def sprite_prefix(creature)
    creature.id.to_s.rjust(4, '0')
  end

  # Returns an array of possible suffixes for a given creature based on its attributes.
  #
  # The suffixes are determined as follows:
  # - 's_01' / '_01' (shiny or not) only, for a creature in a form other than the base one (no female sprite for
  #   the forms, and never the sprite of the base form)
  # - 'sf' if the creature is both shiny and female
  # - 's'  if the creature is shiny
  # - 'f'  if the creature is female
  # - ''   always included as the default suffix
  #
  # Duplicate suffixes are removed from the result.
  #
  # @param creature [Object] The creature object, expected to respond to `shiny?`, `female?` and `form`.
  # @return [Array<String>] An array of unique suffix strings.
  def each_possible_suffix(creature)
    return ["#{'s' if creature.shiny?}_#{creature.form.to_s.rjust(2, '0')}"] if creature.form.to_i > 0

    suffixes = []
    suffixes << 'sf' if creature.shiny? && creature.female?
    suffixes << 's'  if creature.shiny?
    suffixes << 'f'  if creature.female?
    suffixes << ''

    suffixes.uniq
  end

  # Generates the file path for a sprite asset based on the provided folder, prefix, and suffix.
  #
  # @param folder [String] the name of the folder containing the sprite
  # @param prefix [String] the prefix for the sprite file name
  # @param suffix [String] the suffix for the sprite file name (e.g., file extension)
  # @return [String] the constructed sprite file path in the format "starter/{folder}/{prefix}{suffix}"
  def sprite_path(folder, prefix, suffix)
    "starter/#{folder}/#{prefix}#{suffix}"
  end
end

module FogUtils
  module_function

  # Fait décroître progressivement l'opacité du fog jusqu'à 0
  # step : quantité soustraite par appel (1 = très lent, 10 = rapide)
  def fade_out(step = 1)
    return if $game_map.nil? || $game_map.fog_opacity <= 0
    $game_map.fog_opacity -= step
    $game_map.fog_opacity = 0 if $game_map.fog_opacity < 0
  end
end