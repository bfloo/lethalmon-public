module UI
  # Affichage du minijeu de pêche (état lu dans Fishing::Minigame).
  # Images dans graphics/interface/fishing/ (formats détaillés dans scripts/52 Fishing/README.md)
  class FishingMinigame < SpriteStack
    # Dossier des images
    FOLDER = 'fishing/'
    # Taille de frame.png
    FRAME_SIZE = [40, 156]
    # Colonne d'eau dans frame.png
    TRACK_POS = [6, 6]
    TRACK_SIZE = [18, 144]
    # Jauge dans frame.png
    GAUGE_POS = [28, 6]
    GAUGE_SIZE = [6, 144]
    # Hauteur des bords non étirés de zone.png
    ZONE_CAP = 3
    # Taille d'une case de fish.png
    FISH_SIZE = 16
    # Frames entre deux images de la proie
    FISH_ANIMATION_DELAY = 8
    # Écart entre le joueur et le cadre
    PLAYER_GAP = 20
    # Marge avec les bords de l'écran
    SCREEN_MARGIN = 4
    # Glissement vertical à l'apparition
    INTRO_SLIDE = 8
    # Opacité relative de la zone quand la proie en est sortie
    ZONE_IDLE_OPACITY = 0.6
    # Tremblement de fuite
    ESCAPE_SHAKE = [-2, 2, -1, 1]
    # z du minijeu
    Z = 100
    # Part de la disparition passée à pleine opacité
    OUTRO_HOLD = 0.75
    # Scintillements d'une proie shiny
    SPARKLE_COUNT = 3
    SPARKLE_PERIOD = 36
    SPARKLE_RANGE = 11
    # Hauteur d'une ligne de texte
    TEXT_HEIGHT = 16
    # Bannière « Prise parfaite ! »
    BANNER_Y = 36
    BANNER_DROP_FRAMES = 16
    BANNER_DROP_HEIGHT = 48
    BANNER_TEXT_COLOR = 10

    # Scintillement : sprite, décalage de phase et position autour de la proie
    Sparkle = Struct.new(:sprite, :phase, :dx, :dy)

    # @return [Fishing::Minigame]
    attr_reader :minigame

    # @param viewport [Viewport]
    # @param minigame [Fishing::Minigame]
    def initialize(viewport, minigame)
      @minigame = minigame
      @scale = TRACK_SIZE[1] / Fishing::Minigame::TRACK_HEIGHT
      super(viewport, *base_position(viewport))
      @base_x = @x
      @base_y = @y
      create_sprites
      self.z = Z
      update
    end

    def update
      offset_x, offset_y, alpha = animation_state
      set_position(@base_x + offset_x, @base_y + offset_y)
      update_zone(alpha)
      update_fish(alpha)
      update_sparkles(alpha)
      update_gauge(alpha)
      update_banner(alpha)
      @frame.opacity = alpha
    end

    private

    # Position du cadre, à côté du joueur (screen_x/y sont à multiplier par TILE_ZOOM)
    # @param viewport [Viewport]
    # @return [Array<Integer>]
    def base_position(viewport)
      width = viewport.rect.width
      height = viewport.rect.height
      player_x = ($game_player.screen_x * Sprite_Character::TILE_ZOOM).round
      player_y = ($game_player.screen_y * Sprite_Character::TILE_ZOOM).round
      x = player_x < width / 2 ? player_x + PLAYER_GAP : player_x - PLAYER_GAP - FRAME_SIZE[0]
      y = player_y - 16 - FRAME_SIZE[1] / 2
      return [
        x.clamp(SCREEN_MARGIN, width - FRAME_SIZE[0] - SCREEN_MARGIN),
        y.clamp(SCREEN_MARGIN, height - FRAME_SIZE[1] - SCREEN_MARGIN)
      ]
    end

    def create_sprites
      @frame = add_sprite(0, 0, "#{FOLDER}frame")
      create_zone
      @gauge = add_sprite(*GAUGE_POS, "#{FOLDER}gauge")
      @fish = add_sprite(0, 0, "#{FOLDER}fish")
      create_sparkles if @minigame.shiny
    end

    def create_sparkles
      @sparkles = Array.new(SPARKLE_COUNT) do |index|
        Sparkle.new(add_sprite(0, 0, "#{FOLDER}sparkle"), index * SPARKLE_PERIOD / SPARKLE_COUNT, 0, 0)
      end
    end

    # Bannière en coordonnées écran (ne suit pas le cadre)
    def create_banner
      @banner = add_sprite(0, 0, "#{FOLDER}perfect")
      @banner_x = (viewport.rect.width - @banner.bitmap.width) / 2
      @banner_text = add_text(0, 0, @banner.bitmap.width, TEXT_HEIGHT, ext_text(Fishing::TEXT_FILE, Fishing::TEXT_PERFECT), 1, color: BANNER_TEXT_COLOR)
      @banner.z = @banner_text.z = Z + 10
    end

    # Zone en 3 morceaux : haut, milieu étiré, bas
    def create_zone
      zone = RPG::Cache.interface("#{FOLDER}zone")
      @zone_height = [(@minigame.bar_height * @scale).round, ZONE_CAP * 2 + 1].max
      @zone_parts = [
        [0, ZONE_CAP],
        [ZONE_CAP, 1],
        [zone.height - ZONE_CAP, ZONE_CAP]
      ].map do |src_y, src_height|
        sprite = add_sprite(0, 0, NO_INITIAL_IMAGE)
        sprite.bitmap = zone
        sprite.src_rect.set(0, src_y, zone.width, src_height)
        next sprite
      end
      @zone_parts[1].zoom_y = @zone_height - ZONE_CAP * 2
    end

    # Décalage et opacité selon la phase
    # @return [Array] [offset_x, offset_y, opacité]
    def animation_state
      return [0, (INTRO_SLIDE * (1 - @minigame.intro_ratio)).round, (255 * @minigame.intro_ratio).round] if @minigame.state == :intro
      return [0, 0, 255] unless @minigame.finished?

      ratio = @minigame.outro_ratio
      alpha = ratio < OUTRO_HOLD ? 255 : (255 * (1 - ratio) / (1 - OUTRO_HOLD)).round
      shaking = !@minigame.success? && ratio < 0.5
      return [shaking ? ESCAPE_SHAKE[@minigame.state_frame % ESCAPE_SHAKE.size] : 0, 0, alpha]
    end

    # @param alpha [Integer]
    def update_zone(alpha)
      x = @x + TRACK_POS[0]
      y = @y + TRACK_POS[1] + (@minigame.bar_pos * @scale).round
      @zone_parts[0].set_position(x, y)
      @zone_parts[1].set_position(x, y + ZONE_CAP)
      @zone_parts[2].set_position(x, y + @zone_height - ZONE_CAP)
      @zone_parts.each { |sprite| sprite.opacity = (alpha * zone_opacity).round }
    end

    # Opacité de la zone : pleine si la proie est dedans, clignotante à la prise
    # @return [Float]
    def zone_opacity
      if @minigame.success? && @minigame.state_frame < Fishing::MINIGAME[:outro_frames] / 2
        return (@minigame.state_frame / 4).even? ? 1.0 : ZONE_IDLE_OPACITY
      end
      return 1.0 if @minigame.in_zone? || @minigame.state == :intro

      return ZONE_IDLE_OPACITY
    end

    # La proie gigote hors de la zone
    # @param alpha [Integer]
    def update_fish(alpha)
      animation_frame = (Graphics.frame_count / FISH_ANIMATION_DELAY) % 2
      @fish.src_rect.set(animation_frame * FISH_SIZE, @minigame.look * FISH_SIZE, FISH_SIZE, FISH_SIZE)
      center = (@minigame.fish_pos + Fishing::Minigame::FISH_SIZE / 2) * @scale
      jitter = @minigame.state == :playing && !@minigame.in_zone? ? rand(-1..1) : 0
      @fish.set_position(@x + TRACK_POS[0] + (TRACK_SIZE[0] - FISH_SIZE) / 2 + jitter,
                         @y + TRACK_POS[1] + center.round - FISH_SIZE / 2)
      @fish.opacity = alpha
    end

    # Chaque scintillement brille puis réapparaît ailleurs autour de la proie
    # @param alpha [Integer]
    def update_sparkles(alpha)
      return unless @sparkles

      bitmap = @sparkles.first.sprite.bitmap
      center_x = @fish.x + (FISH_SIZE - bitmap.width) / 2
      center_y = @fish.y + (FISH_SIZE - bitmap.height) / 2
      @sparkles.each do |sparkle|
        time = (Graphics.frame_count + sparkle.phase) % SPARKLE_PERIOD
        if time == 0
          sparkle.dx = rand(-SPARKLE_RANGE..SPARKLE_RANGE)
          sparkle.dy = rand(-SPARKLE_RANGE..SPARKLE_RANGE)
        end
        sparkle.sprite.set_position(center_x + sparkle.dx, center_y + sparkle.dy)
        sparkle.sprite.opacity = (alpha * Math.sin(Math::PI * time / SPARKLE_PERIOD)).round
      end
    end

    # La bannière tombe avec un léger rebond puis s'efface avec le minijeu
    # @param alpha [Integer]
    def update_banner(alpha)
      return unless @minigame.perfect?

      create_banner unless @banner
      progress = (@minigame.state_frame.to_f / BANNER_DROP_FRAMES).clamp(0.0, 1.0)
      y = BANNER_Y - ((1 - ease_out_back(progress)) * BANNER_DROP_HEIGHT).round
      @banner.set_position(@banner_x, y)
      @banner_text.x = @banner_x
      @banner_text.y = y + (@banner.bitmap.height - TEXT_HEIGHT) / 2 - Text::Util::FOY
      @banner.opacity = @banner_text.opacity = alpha
    end

    # @param progress [Float] 0..1
    # @return [Float] dépasse légèrement 1 avant d'y revenir
    def ease_out_back(progress)
      overshoot = 1.70158
      return 1 + (overshoot + 1) * (progress - 1)**3 + overshoot * (progress - 1)**2
    end

    # @param alpha [Integer]
    def update_gauge(alpha)
      height = (@minigame.progress * GAUGE_SIZE[1]).round
      @gauge.visible = height > 0
      return unless @gauge.visible

      @gauge.src_rect.set(0, GAUGE_SIZE[1] - height, GAUGE_SIZE[0], height)
      @gauge.set_position(@x + GAUGE_POS[0], @y + GAUGE_POS[1] + GAUGE_SIZE[1] - height)
      @gauge.opacity = alpha
    end
  end
end
