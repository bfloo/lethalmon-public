# =============================================================================
# 003 Base.rb
# Classe mère d'un effet overworld.
#
# Deux niveaux :
# - Méthodes de CLASSE (on_start / on_update / on_stop / on_end) : logique
#   indépendante de l'affichage (son, etc.), appelées depuis MapEffects même
#   quand aucun sprite n'existe.
# - Méthodes d'INSTANCE (setup / prefill / update_effect / on_dispose) : rendu,
#   l'objet est recréé à chaque changement de map par Spriteset_Map.
# =============================================================================
module MapEffects
  class Base
    # Sous-dossier des graphismes dans graphics/animations/map_effects/
    GRAPHICS_FOLDER = ''

    # @return [Hash] l'état persistant de l'effet
    attr_reader :state
    # @return [Integer] génération des paramètres au moment de la création
    attr_reader :generation

    class << self
      # Paramètres par défaut, fusionnés avec ceux de la commande d'event
      # @return [Hash]
      def default_params
        {}
      end

      # Appelé à chaque map_effect (lancement ou modification)
      # @param state [Hash]
      def on_start(state); end

      # Appelé à chaque frame de la Scene_Map tant que l'effet existe
      # @param state [Hash]
      def on_update(state); end

      # Appelé au stop_map_effect
      # @param state [Hash]
      # @param duration [Integer] durée du fondu en frames
      def on_stop(state, duration); end

      # Appelé quand le fondu de sortie est terminé (l'état va être supprimé)
      # @param state [Hash]
      def on_end(state); end

      # Appelé quand le joueur quitte la map de l'effet (l'état va être supprimé)
      # @param state [Hash]
      def on_leave_map(state)
        on_end(state)
      end
    end

    # @param viewport [Viewport] viewport de la map
    # @param symbol [Symbol]
    # @param state [Hash]
    def initialize(viewport, symbol, state)
      @viewport = viewport
      @symbol = symbol
      @state = state
      @generation = state[:generation]
      @params = state[:params]
      @particles = []
      @sprites = []
      @tick = 0
      setup
      prefill if power > 0
    end

    # Met à jour l'effet
    def update
      # La 1re mise à jour est toujours faite pour placer les sprites pré-remplis
      return if @tick > 0 && Graphics::FPSBalancer.global.skipping?

      @tick += 1
      update_effect
    end

    # Indique si l'effet doit encore être affiché : tant qu'il est lancé, puis
    # le temps que les particules encore à l'écran finissent leur course
    # @return [Boolean]
    def alive?
      return true if attached?
      return false if @state[:instant]

      @particles.any?(&:on?)
    end

    # Libère tous les sprites
    def dispose
      on_dispose
      @particles.each(&:dispose)
      @sprites.each { |sprite| sprite.dispose unless sprite.disposed? }
      @particles.clear
      @sprites.clear
    end

    private

    # Création des sprites (à surcharger)
    def setup; end

    # Remplit l'écran quand l'effet apparaît déjà lancé (changement de map, chargement)
    def prefill; end

    # Mise à jour de chaque frame (à surcharger)
    def update_effect; end

    # Libération des ressources propres à l'effet (à surcharger)
    def on_dispose; end

    # Indique si l'état de l'effet est toujours enregistré
    # @return [Boolean]
    def attached?
      MapEffects.states[@symbol].equal?(@state)
    end

    # @return [Float] puissance courante (0..10)
    def power
      @state[:power]
    end

    # @return [Float] puissance normalisée (0..1)
    def intensity
      power / MAX_POWER
    end

    # Nombre d'éléments actifs selon l'intensité
    # @param max [Integer]
    # @return [Integer]
    def active_count(max)
      (max * intensity).round
    end

    # @return [Float] position x de la caméra en pixels
    def camera_x
      $game_map.display_x / 8.0
    end

    # @return [Float] position y de la caméra en pixels
    def camera_y
      $game_map.display_y / 8.0
    end

    # @return [Integer]
    def screen_width
      @viewport.rect.width
    end

    # @return [Integer]
    def screen_height
      @viewport.rect.height
    end

    # Charge un graphisme de l'effet (graphics/animations/map_effects/<dossier>/<nom>.png)
    # @param name [String]
    # @return [Texture]
    def bitmap(name)
      RPG::Cache.animation("#{GRAPHICS_ROOT}/#{self.class::GRAPHICS_FOLDER}/#{name}")
    end

    # Crée une particule gérée par l'effet
    # @param z_offset [Integer] décalage de z par rapport à MapEffects::Z
    # @return [MapEffects::Particle]
    def add_particle(z_offset)
      particle = Particle.new(@viewport, Z + z_offset)
      @particles << particle
      return particle
    end

    # Crée un sprite simple géré par l'effet
    # @param z_offset [Integer]
    # @return [Sprite]
    def add_sprite(z_offset)
      sprite = Sprite.new(@viewport)
      sprite.z = Z + z_offset
      @sprites << sprite
      return sprite
    end

    # Tire un nombre dans un intervalle de flottants (accepte un intervalle nul)
    # @param range [Range]
    # @return [Float]
    def rand_in(range)
      range.begin == range.end ? range.begin.to_f : rand(range)
    end

    # Positionne le sprite d'une particule à l'écran, au pixel près.
    # particle.x/y = coin haut-gauche (monde) ; l'origine du sprite (ox/oy) est compensée,
    # ce qui permet de la centrer pour que mirror/angle se fassent sur place.
    # @param particle [MapEffects::Particle]
    # @param opacity [Float] opacité 0..1
    # @param offset_y [Integer]
    def place(particle, opacity, offset_y = 0)
      sprite = particle.sprite
      sprite.x = (particle.x - camera_x).round + (sprite.ox * sprite.zoom_x).round
      sprite.y = (particle.y - camera_y).round + (sprite.oy * sprite.zoom_y).round + offset_y
      sprite.opacity = (opacity * 255).round.clamp(0, 255)
    end
  end
end
