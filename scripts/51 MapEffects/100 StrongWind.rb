# =============================================================================
# 100 StrongWind.rb
# Effet overworld :strong_wind — vent violent en pixel art.
#
# Couches (de l'arrière vers l'avant) :
#   voile de souffle -> traînées (3 plans) -> débris -> tourbillons
# Graphismes : graphics/animations/map_effects/strong_wind/ (dessinés vent vers la droite,
# tournés/retournés par le code pour les autres directions)
#   - streak_*.png, veil*.png : une image chacun
#   - curl.png   : 16 frames côte à côte
#   - leaves.png : 4 frames (colonnes) x 3 teintes (lignes)
#   - petals.png : 4 frames x 2 teintes ; grains.png : 1 frame x 3 variantes
# Son : BGS de vent en boucle (volume selon la puissance), rafales SE optionnelles.
#
# Paramètres : debris: (:leaves, :dust, :petals, nil)
#              direction: (:right, :left, :up, :down)
#              sound: (true/false), bgs: (nom de BGS ou nil), bgs_pitch: (Integer),
#              gusts: (noms de SE, [] pour aucun)
#
# Les particules sont positionnées dans le "repère du vent" :
#   x = position dans le sens du vent, y = position en travers,
# puis converties en coordonnées écran selon la direction (cf. place_wind).
# =============================================================================
module MapEffects
  class StrongWind < Base
    GRAPHICS_FOLDER = 'strong_wind'

    # Nombre maximum d'éléments par couche (à puissance 10)
    MAX_VEIL = 6
    MAX_STREAK = 36
    MAX_CURL = 4

    # Décalages de z par couche
    Z_TINT = 0
    Z_VEIL = 1
    Z_STREAK = 2
    Z_DEBRIS = 3
    Z_CURL = 4

    # Direction => [sens (+1/-1), vent vertical ?, angle des sprites, miroir ?]
    # Angle en convention RGSS (positif = anti-horaire) : les PNG pointent vers la droite.
    DIRECTIONS = {
      right: [1, false, 0, false],
      left: [-1, false, 0, true],
      down: [1, true, -90, false],
      up: [-1, true, 90, false]
    }

    # Plans de traînées : lointain (lent, pâle), moyen, proche (rapide, opaque)
    LAYERS = [
      { files: %w[streak_s streak_bend], speed: 7.0, alpha: 0.4 },
      { files: %w[streak_s streak_m streak_bend], speed: 10.5, alpha: 0.7 },
      { files: %w[streak_m streak_l], speed: 14.5, alpha: 1.0 }
    ]

    # Tourbillons
    CURL_FRAMES = 16
    CURL_FRAME_TICKS = 2
    CURL_SPEED = 6.0
    CURL_SPAWN_CHANCE = 0.025

    # Groupes de débris. loop = probabilité par frame de faire un looping (à puissance 10)
    DEBRIS = {
      leaves: [
        { file: 'leaves', frames: 4, variants: 3, count: 34, speed: 4.5..7.0, amp: 3.0..8.0,
          freq: 0.05..0.11, every: 3.0..6.0, loop: 1 / 260.0, alpha: 1.0..1.0 }
      ],
      petals: [
        { file: 'petals', frames: 4, variants: 2, count: 36, speed: 3.2..5.5, amp: 4.0..10.0,
          freq: 0.04..0.09, every: 4.0..7.0, loop: 1 / 180.0, alpha: 1.0..1.0 }
      ],
      dust: [
        { file: 'grains', frames: 1, variants: 3, count: 48, speed: 7.0..11.0, amp: 0.0..1.5,
          freq: 0.05..0.1, every: nil, loop: 1 / 600.0, alpha: 0.7..1.0 },
        { file: 'puff', frames: 1, variants: 1, count: 10, speed: 5.0..8.0, amp: 1.0..2.0,
          freq: 0.03..0.06, every: nil, loop: 0.0, alpha: 0.5..0.85 }
      ]
    }

    # Voile de poussière plein écran (mode :dust)
    DUST_TINT_COLOR = [210, 180, 120]
    DUST_TINT_OPACITY = 0.1

    # Son par défaut (modifiable par event : bgs:, bgs_pitch:, gusts:)
    DEFAULT_BGS = 'wind'
    DEFAULT_GUSTS = []
    # Volume du BGS = base + puissance cible x pas (puissance 7 => 58, puissance 10 => 70)
    BGS_VOLUME_BASE = 30
    BGS_VOLUME_PER_POWER = 4
    GUST_DELAY = 240..540

    class << self
      # @return [Hash]
      def default_params
        { debris: :leaves, direction: :right, sound: true, bgs: DEFAULT_BGS, bgs_pitch: 100, gusts: DEFAULT_GUSTS }
      end

      # Lance (ou ajuste) le BGS de vent
      # @param state [Hash]
      def on_start(state)
        return release_bgs(state) unless bgs_name(state)

        state[:saved_bgs] = $game_system.playing_bgs unless state.key?(:saved_bgs) || wind_playing?(state)
        state[:gust_timer] ||= rand(GUST_DELAY)
        play_wind(state)
      end

      # Garde le canal BGS (l'autoplay d'une map peut le remplacer) et joue les rafales
      # @param state [Hash]
      def on_update(state)
        params = state[:params]
        return unless params[:sound] && state[:target] > 0

        if bgs_name(state) && !wind_playing?(state)
          state[:saved_bgs] = $game_system.playing_bgs
          play_wind(state)
        end
        gusts = params[:gusts] || []
        return if gusts.empty?

        state[:gust_timer] = (state[:gust_timer] || 0) - 1
        return if state[:gust_timer] > 0

        state[:gust_timer] = rand(GUST_DELAY)
        volume = (40 + state[:power] * 5).round.clamp(0, 100)
        $game_system.se_play(RPG::AudioFile.new(gusts.sample, volume, rand(85..110)))
      end

      # Fondu de sortie du BGS de vent
      # @param state [Hash]
      # @param duration [Integer]
      def on_stop(state, duration)
        return unless bgs_name(state) && wind_playing?(state)

        # bgs_fade attend des secondes entières (converties en ms entières par Audio)
        duration > 0 ? $game_system.bgs_fade((duration / 60.0).ceil) : $game_system.bgs_play(nil)
      end

      # Rend le BGS d'origine de la map
      # @param state [Hash]
      def on_end(state)
        release_bgs(state)
      end

      # Changement de map : si la nouvelle map a lancé son propre BGS, on le laisse ;
      # sinon on coupe le vent en rendant le BGS mémorisé (comme RMXP sans autoplay)
      # @param state [Hash]
      def on_leave_map(state)
        wind_playing?(state) ? release_bgs(state) : state.delete(:saved_bgs)
      end

      private

      # @param state [Hash]
      # @return [String, nil] BGS du vent, nil si le son ou le BGS est désactivé
      def bgs_name(state)
        params = state[:params]
        return nil unless params[:sound]

        name = params[:bgs]
        name && !name.empty? ? name : nil
      end

      # @param state [Hash]
      # @return [Boolean]
      def wind_playing?(state)
        name = bgs_name(state)
        !name.nil? && $game_system.playing_bgs&.name == name
      end

      # @param state [Hash]
      def play_wind(state)
        volume = (BGS_VOLUME_BASE + state[:target] * BGS_VOLUME_PER_POWER).round.clamp(0, 100)
        $game_system.bgs_play(RPG::AudioFile.new(bgs_name(state), volume, state[:params][:bgs_pitch] || 100))
      end

      # Rejoue le BGS mémorisé au lancement du vent
      # @param state [Hash]
      def release_bgs(state)
        return unless state.key?(:saved_bgs)

        saved = state.delete(:saved_bgs)
        if saved && !saved.name.empty?
          $game_system.bgs_play(saved)
        else
          $game_system.bgs_play(nil)
        end
      end
    end

    private

    def setup
      @sign, @vertical, @angle, @mirror = DIRECTIONS[@params[:direction]] || DIRECTIONS[:right]
      @dust = @params[:debris] == :dust
      @streak_bitmaps = Hash.new { |hash, name| hash[name] = bitmap(name) }
      @veil_bitmap = bitmap(@dust ? 'veil_dust' : 'veil')
      @curl_bitmap = bitmap('curl')
      @veil = Array.new(MAX_VEIL) { add_wind_particle(Z_VEIL) }
      @streaks = Array.new(MAX_STREAK) do |i|
        particle = add_wind_particle(Z_STREAK)
        particle.data = LAYERS[i % 20 < 8 ? 0 : (i % 20 < 15 ? 1 : 2)]
        next particle
      end
      @curls = Array.new(MAX_CURL) { add_wind_particle(Z_CURL) }
      setup_debris
      setup_dust_tint if @dust
    end

    # Crée les particules de débris selon le paramètre debris:
    def setup_debris
      @debris = []
      @debris_sheets = {}
      (DEBRIS[@params[:debris]] || []).each do |group|
        @debris_sheets[group[:file]] = bitmap(group[:file])
        group[:count].times do |i|
          particle = add_wind_particle(Z_DEBRIS)
          particle.data = group
          particle.index = i
          @debris << particle
        end
      end
    end

    # Voile coloré plein écran pour la poussière
    def setup_dust_tint
      image = Image.new(1, 1)
      image.fill_rect(0, 0, 1, 1, Color.new(*DUST_TINT_COLOR))
      @tint_texture = Texture.new(1, 1)
      image.copy_to_bitmap(@tint_texture)
      image.dispose
      @tint = add_sprite(Z_TINT)
      @tint.bitmap = @tint_texture
      @tint.zoom_x = screen_width
      @tint.zoom_y = screen_height
      @tint.opacity = 0
    end

    def on_dispose
      @tint_texture&.dispose
    end

    # Particule orientée selon la direction du vent
    # @param z_offset [Integer]
    # @return [MapEffects::Particle]
    def add_wind_particle(z_offset)
      particle = add_particle(z_offset)
      particle.sprite.mirror = @mirror
      particle.sprite.angle = @angle
      return particle
    end

    def prefill
      nv = active_count(MAX_VEIL)
      ns = active_count(MAX_STREAK)
      @veil.each_with_index { |particle, i| spawn_line(particle, true, true) if i < nv }
      @streaks.each_with_index { |particle, i| spawn_line(particle, false, true) if i < ns }
      @debris.each { |particle| spawn_debris(particle, true) if particle.index < debris_count(particle) }
    end

    # --- Repère du vent --------------------------------------------------------

    # @return [Integer] taille de l'écran dans le sens du vent
    def along_size
      @vertical ? screen_height : screen_width
    end

    # @return [Integer] taille de l'écran en travers du vent
    def across_size
      @vertical ? screen_width : screen_height
    end

    # @return [Float] caméra dans le sens du vent
    def camera_along
      @vertical ? camera_y : camera_x
    end

    # @return [Float] caméra en travers du vent
    def camera_across
      @vertical ? camera_x : camera_y
    end

    # Positionne une particule à l'écran, au pixel près. L'origine du sprite est son
    # centre : la rotation et le miroir se font sur place.
    # @param particle [MapEffects::Particle]
    # @param opacity [Float] opacité 0..1
    # @param offset [Integer] décalage en travers du vent (ondulation)
    def place_wind(particle, opacity, offset = 0)
      sprite = particle.sprite
      along = (particle.x - camera_along).round + (sprite.ox * sprite.zoom_x).round
      across = (particle.y - camera_across).round + sprite.oy + offset
      if @vertical
        sprite.x = across
        sprite.y = along
      else
        sprite.x = along
        sprite.y = across
      end
      sprite.opacity = (opacity * 255).round.clamp(0, 255)
    end

    # Centre l'origine d'un sprite sur un cadre de la taille donnée
    # @param sprite [Sprite]
    # @param width [Integer]
    # @param height [Integer]
    def center_origin(sprite, width, height)
      sprite.ox = width / 2
      sprite.oy = height / 2
    end

    # --- Mise à jour -----------------------------------------------------------

    # @return [Float] les éléments ralentissent quand le vent faiblit
    def speed_factor
      0.55 + 0.45 * intensity
    end

    # @return [Float]
    def alpha_factor
      [1.0, 0.3 + intensity].min
    end

    # @param particle [MapEffects::Particle]
    # @return [Integer] nombre de débris actifs du groupe de cette particule
    def debris_count(particle)
      (particle.data[:count] * intensity).round
    end

    # Position d'apparition côté amont (hors écran), dans le sens du vent
    # @param length [Numeric]
    # @param spread [Numeric]
    # @return [Float]
    def upwind_position(length, spread)
      @sign > 0 ? -length - rand_in(0.0..spread) : along_size + rand_in(0.0..spread)
    end

    def update_effect
      @speed = speed_factor
      @alpha = alpha_factor
      @tint.opacity = (DUST_TINT_OPACITY * intensity * 255).round if @tint
      update_veil
      update_streaks
      update_debris
      update_curls
    end

    def update_veil
      count = active_count(MAX_VEIL)
      @veil.each_with_index do |particle, i|
        unless particle.on?
          next unless i < count

          spawn_line(particle, true, false)
        end
        particle.x += @sign * particle.speed * @speed
        next unless recycle(particle, 2)

        place_wind(particle, particle.alpha * @alpha)
      end
    end

    def update_streaks
      count = active_count(MAX_STREAK)
      @streaks.each_with_index do |particle, i|
        unless particle.on?
          next unless i < count

          spawn_line(particle, false, false)
        end
        particle.x += @sign * particle.speed * @speed
        particle.phase += particle.freq
        next unless recycle(particle, 2)

        place_wind(particle, particle.alpha * @alpha, (Math.sin(particle.phase) * particle.amp).round)
      end
    end

    def update_debris
      @debris.each do |particle|
        unless particle.on?
          next unless particle.index < debris_count(particle)

          spawn_debris(particle, false)
        end
        move_debris(particle)
        next unless recycle(particle, 6)

        place_wind(particle, particle.alpha * @alpha)
      end
    end

    # Poussée du vent + ondulation + looping occasionnel (dans le repère du vent)
    # @param particle [MapEffects::Particle]
    def move_debris(particle)
      group = particle.data
      along = particle.speed * @speed
      across = Math.cos(particle.phase) * particle.amp * particle.freq
      particle.phase += particle.freq
      if particle.loop_t > 0
        step = 2 * Math::PI / particle.loop_n
        angle = particle.loop_t * step
        along = along * 0.15 + particle.loop_r * Math.cos(angle) * step
        across = -particle.loop_r * Math.sin(angle) * step
        particle.loop_t += 1
        particle.loop_t = 0 if particle.loop_t > particle.loop_n
      elsif group[:loop] > 0 && rand < group[:loop] * intensity
        particle.loop_t = 1
        particle.loop_n = rand(22..32)
        particle.loop_r = rand_in(5.0..9.0)
      end
      particle.x += @sign * along
      particle.y += across
      animate_debris(particle) if group[:frames] > 1
    end

    # @param particle [MapEffects::Particle]
    def animate_debris(particle)
      particle.frame_tick += 1
      return if particle.frame_tick < particle.frame_every / @speed

      particle.frame_tick = 0
      particle.frame = (particle.frame + 1) % particle.data[:frames]
      set_debris_frame(particle)
    end

    def update_curls
      count = active_count(MAX_CURL)
      @curls.each_with_index do |particle, i|
        unless particle.on?
          next if i >= count || rand > CURL_SPAWN_CHANCE

          spawn_curl(particle)
        end
        particle.x += @sign * CURL_SPEED * @speed
        particle.frame_tick += 1
        if particle.frame_tick % CURL_FRAME_TICKS == 0
          particle.frame += 1
          next particle.hide if particle.frame >= CURL_FRAMES

          particle.sprite.src_rect.x = particle.frame * particle.width
        end
        place_wind(particle, 1.0)
      end
    end

    # --- Apparitions -----------------------------------------------------------

    # Traînée ou bande de voile
    # @param particle [MapEffects::Particle]
    # @param veil [Boolean]
    # @param anywhere [Boolean] true = n'importe où à l'écran (pré-remplissage)
    def spawn_line(particle, veil, anywhere)
      sprite = particle.sprite
      if veil
        sprite.bitmap = @veil_bitmap
        sprite.zoom_x = [2, 3].sample
        particle.speed = rand_in(16.0..20.0)
        particle.alpha = rand_in(0.14..0.26) * (@dust ? 1.8 : 1.0)
        particle.amp = 0.0
      else
        layer = particle.data
        sprite.bitmap = @streak_bitmaps[layer[:files].sample]
        sprite.zoom_x = 1
        particle.speed = layer[:speed] * rand_in(0.9..1.1)
        particle.alpha = layer[:alpha]
        particle.amp = rand_in(0.0..2.0)
      end
      texture = sprite.bitmap
      sprite.src_rect.set(0, 0, texture.width, texture.height)
      center_origin(sprite, texture.width, texture.height)
      particle.width = texture.width * sprite.zoom_x
      particle.height = texture.height
      particle.freq = rand_in(0.03..0.07)
      particle.phase = rand_in(0.0..6.28)
      particle.x = camera_along + (anywhere ? rand_in(-particle.width.to_f..along_size.to_f) : upwind_position(particle.width, along_size * 0.8))
      particle.y = camera_across + rand_in(-4.0..(across_size + 4.0))
      particle.show
    end

    # @param particle [MapEffects::Particle]
    # @param anywhere [Boolean]
    def spawn_debris(particle, anywhere)
      group = particle.data
      sheet = @debris_sheets[group[:file]]
      sprite = particle.sprite
      sprite.bitmap = sheet
      particle.width = sheet.width / group[:frames]
      particle.height = sheet.height / group[:variants]
      center_origin(sprite, particle.width, particle.height)
      particle.variant = rand(group[:variants])
      particle.frame = rand(group[:frames])
      particle.frame_tick = 0
      particle.frame_every = group[:every] ? rand_in(group[:every]) : 0.0
      particle.speed = rand_in(group[:speed])
      particle.amp = rand_in(group[:amp])
      particle.freq = rand_in(group[:freq])
      particle.phase = rand_in(0.0..6.28)
      particle.alpha = rand_in(group[:alpha])
      particle.loop_t = 0
      set_debris_frame(particle)
      particle.x = camera_along + (anywhere ? rand_in(0.0..along_size.to_f) : upwind_position(particle.width, 60))
      particle.y = camera_across + rand_in(-8.0..(across_size + 8.0))
      particle.show
    end

    # @param particle [MapEffects::Particle]
    def set_debris_frame(particle)
      particle.sprite.src_rect.set(particle.frame * particle.width, particle.variant * particle.height,
                                   particle.width, particle.height)
    end

    # @param particle [MapEffects::Particle]
    def spawn_curl(particle)
      sprite = particle.sprite
      sprite.bitmap = @curl_bitmap
      particle.width = @curl_bitmap.width / CURL_FRAMES
      particle.height = @curl_bitmap.height
      sprite.src_rect.set(0, 0, particle.width, particle.height)
      center_origin(sprite, particle.width, particle.height)
      particle.frame = 0
      particle.frame_tick = 0
      particle.x = camera_along + rand_in(-10.0..(along_size - 46.0))
      particle.y = camera_across + rand_in(8.0..(across_size - 24.0))
      particle.show
    end

    # Recycle une particule : sortie côté aval (cachée), trop loin en amont
    # (caméra rapide) ou hors écran en travers (bouclage)
    # @param particle [MapEffects::Particle]
    # @param thickness [Integer] épaisseur en travers
    # @return [Boolean] true si la particule est toujours affichée
    def recycle(particle, thickness)
      pos = particle.x - camera_along
      cross = particle.y - camera_across
      length = particle.width
      if @sign > 0 ? pos > along_size + 8 : pos + length < -8
        particle.hide
        return false
      end
      particle.x += @sign * (along_size + length) if @sign > 0 ? pos < -length - along_size : pos > 2 * along_size
      if cross < -thickness - 8
        particle.y += across_size + thickness + 16
      elsif cross > across_size + 8
        particle.y -= across_size + thickness + 16
      end
      return true
    end
  end

  register(:strong_wind, StrongWind)
end
