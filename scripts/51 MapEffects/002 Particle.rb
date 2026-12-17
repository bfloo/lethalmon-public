# =============================================================================
# 002 Particle.rb
# Particule d'un effet overworld : un Sprite + ses données de mouvement.
# Les coordonnées x/y sont en pixels "monde" (ancrées à la map) : la position
# écran est calculée à chaque frame en retirant la caméra (cf. Base#place).
# =============================================================================
module MapEffects
  class Particle
    # @return [Sprite]
    attr_reader :sprite
    # Position monde, taille affichée (zoom inclus)
    attr_accessor :x, :y, :width, :height
    # Mouvement : vitesse, opacité relative (0..1), ondulation (amplitude, fréquence, phase)
    attr_accessor :speed, :alpha, :amp, :freq, :phase
    # Animation : frame courante, compteur, nb de ticks par frame, variante (ligne de la planche)
    attr_accessor :frame, :frame_tick, :frame_every, :variant
    # Looping : progression, durée, rayon (0 = pas de looping en cours)
    attr_accessor :loop_t, :loop_n, :loop_r
    # Données libres de l'effet (couche, groupe de débris...) et index dans son groupe
    attr_accessor :data, :index

    # @param viewport [Viewport]
    # @param z [Integer]
    def initialize(viewport, z)
      @sprite = Sprite.new(viewport)
      @sprite.z = z
      @sprite.visible = false
      @on = false
      @x = @y = 0.0
      @width = @height = 0
      @speed = @amp = @freq = @phase = 0.0
      @alpha = 1.0
      @frame = @frame_tick = @variant = @loop_t = @loop_n = @index = 0
      @loop_r = 0.0
    end

    # Indique si la particule est affichée
    # @return [Boolean]
    def on?
      @on
    end

    # Affiche la particule
    def show
      @on = true
      @sprite.visible = true
    end

    # Cache la particule (elle pourra être réutilisée)
    def hide
      @on = false
      @sprite.visible = false
    end

    # Libère le sprite
    def dispose
      @sprite.dispose unless @sprite.disposed?
    end
  end
end
