# =============================================================================
# 230_FieldEffectSprite.rb
#
# Effets de champ PERSISTANTS : un décor qui reste à l'écran tant qu'un effet de
# combat est actif (Trick Room, et tout ce qu'on voudra y ajouter).
#
# POURQUOI UN SYSTÈME À PART, ET NON UN TERRAIN DE PLUS DANS UI::TerrainSprite :
# `TerrainSprite#show_terrain_animation` appelle `stop_current_animation` avant
# de lancer le nouveau, donc un seul terrain vit à la fois — c'est correct, PSDK
# n'a qu'un `fterrain`. Or Trick Room n'est PAS un terrain : c'est un
# `Effects::TrickRoom` rangé dans `logic.terrain_effects`, et il peut coexister
# avec le Champ Herbu ou le Champ Psychique. L'y brancher aurait donc effacé le
# terrain en place, ce qu'on veut justement éviter.
#
# DÉCLENCHEMENT PAR OBSERVATION, ET NON PAR ÉVÉNEMENT. Le manager regarde à
# chaque frame si l'effet est présent dans `logic.terrain_effects` :
# `EffectsHandler#has?(:trick_room)` compare le `name` de chaque effet. C'est
# volontairement passif, et cela couvre sans rien coder de plus les quatre
# façons dont l'état peut changer : la pose de l'attaque, son expiration au bout
# de 5 tours, son annulation par un second Trick Room (le move supprime alors
# l'effet), et la fin du combat. Aucun override de pokemonsdk n'est nécessaire.
# =============================================================================

module UI
  # Gestionnaire des effets de champ persistants. Tenu par Battle::Visual, il
  # allume et éteint les effets enregistrés selon l'état de la logique.
  class FieldEffectSprite
    # Effets enregistrés
    # @return [Hash{ Symbol => Class }]
    @registered = {}

    class << self
      # Enregistre une classe d'effet de champ
      # @param name [Symbol] nom de l'effet, tel que le renvoie `Effects::EffectBase#name`
      # @param klass [Class] classe chargée de l'affichage
      # @return [void]
      def register(name, klass)
        @registered[name] = klass
      end

      # @return [Hash{ Symbol => Class }]
      attr_reader :registered
    end

    # @param viewport [Viewport] viewport du combat (celui du fond et des combattants)
    # @param scene [Battle::Scene]
    def initialize(viewport, scene)
      @viewport = viewport
      @scene = scene
      @active = {}
    end

    # Compare l'état de la logique à ce qui est affiché, et corrige l'écart.
    # @return [void]
    def update
      self.class.registered.each do |name, klass|
        wanted = effect_active?(name)
        current = @active[name]

        if wanted && current.nil?
          @active[name] = klass.new(@viewport, @scene)
          @active[name].start
        elsif !wanted && current && !current.fading_out?
          current.fade_out
        end
      end

      @active.each_value(&:update)
      # Un effet qui a fini de disparaître libère ses sprites et sa place : le
      # même effet peut donc être reposé dans le même combat.
      @active.delete_if do |_, effect|
        next false unless effect.finished?

        effect.dispose_sprites
        true
      end
    end

    # Libère tous les effets (fin de combat)
    # @return [void]
    def dispose_all
      @active.each_value(&:dispose_sprites)
      @active.clear
    end

    private

    # L'effet est-il actif dans la logique du combat ?
    # @param name [Symbol]
    # @return [Boolean]
    def effect_active?(name)
      logic = @scene&.logic
      return false unless logic.respond_to?(:terrain_effects)

      return logic.terrain_effects.has?(name)
    end
  end
end

# ---------------------------------------------------------------------------
# Branchement dans Battle::Visual, sur le modèle de 220 TerrainVisualHook.rb
# ---------------------------------------------------------------------------
module Battle
  class Visual
    module FieldEffectHook
      # Create the field effect sprite once the real graphics (and @viewport)
      # exist. Deliberately NOT done in #initialize: at that point @viewport is
      # still nil (Visual#initialize does not create it, Visual#create_graphics
      # does, called later by Scene#main_begin). See 220 TerrainVisualHook.rb
      # for the same pitfall.
      def create_graphics
        super
        @field_effect_sprite = UI::FieldEffectSprite.new(@viewport, @scene)
      end

      def update
        super
        @field_effect_sprite&.update
      end

      def dispose
        @field_effect_sprite&.dispose_all
        super
      end
    end

    prepend FieldEffectHook
  end
end
