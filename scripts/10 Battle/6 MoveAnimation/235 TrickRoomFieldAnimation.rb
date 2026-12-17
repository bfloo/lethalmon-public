# =============================================================================
# 235_TrickRoomFieldAnimation.rb
#
# Décor persistant de Trick Room : une pièce quadrillée en perspective, posée
# DERRIÈRE les combattants, qui reste tant que l'effet est actif (5 tours).
#
# La ressource est la nôtre (`graphics/animations/terrain/trick_room_grid.png`)
# et non la planche du pack MaSe, mais sa géométrie a été mesurée au pixel et reproduite : un mur frontal quadrillé, soudé à un sol en perspective
# dont les lignes fuyantes partent des verticales du mur.
#
# ⚠️ LE Z EST SOUS LES COMBATTANTS, et c'est voulu. Un
# battler vaut 501 + sa position en bank 0 et 101 + sa position en bank 1
# (`PokemonSprite#basic_z_position`), donc un décor à 25 passe derrière eux tout
# en restant au-dessus du fond de combat. À ne pas confondre avec les animations
# de terrain de ce dossier, qui sont à 1049-1050 et passent DEVANT les
# combattants : ce sont des particules qui volent dans la scène, pas un sol.
#
# ⚠️ LA GRILLE EST FIXE, et c'est délibéré. Une première version faisait défiler
# le sol sur 8 frames précalculées : le rendu faisait trop
# synthwave rétro-futuriste, et la planche de MaSe est elle-même
# une image fixe. Le seul mouvement de la figure tient dans son ARRIVÉE : la
# pièce se referme depuis un zoom de 1,6.
#
# LA DISTORSION est portée par un shader GLSL dédié,
# `graphics/shaders/trick_room_distortion.frag` : toute la grille frémit en
# permanence, sans motif perceptible.
# ⚠️ Une première version localisait l'effet dans une « goutte » — un anneau se
# propageant depuis un point, relancé ailleurs à chaque cycle. Techniquement elle
# marchait, mais sa logique même la rendait INÉGALE : par construction, une zone
# se déformait pendant que le reste restait figé. Le but est que
# toute la grille subisse de petites distorsions, un peu en
# permanence, avec l'impression que cette distorsion est
# aléatoire. D'où un champ de déplacement global, sans cycle ni relance : il
# n'y a plus rien à cadencer, le temps avance et c'est tout.
#
# ⚠️ Contrairement à `00 Helpers/003 SpriteWave.rb`, aucune précaution de
# sérialisation n'est nécessaire ici : ce décor n'est pas une animation Yuki
# Marshal-dumpée à l'enregistrement, c'est un objet créé à l'exécution. Le shader
# peut donc être instancié et piloté directement.
# =============================================================================

Shader.register(:trick_room_distortion, 'graphics/shaders/trick_room_distortion.frag', alpha_process: true)

module UI
  class FieldEffectSprite
    # Pièce quadrillée en perspective de Trick Room
    class TrickRoomAnimation
      # ── Réglages ────────────────────────────────────────────────────────────
      BITMAP_PATH = 'terrain/trick_room_grid'
      OPACITY     = 110  # assez pour se lire, assez peu pour ne pas manger le décor
      ZOOM_IN     = 1.6  # la pièce arrive de loin et se referme sur la scène
      FADE_IN     = 26   # durée de l'arrivée, en frames (~0,43 s)
      FADE_OUT    = 20   # durée de la disparition, en frames
      SPRITE_Z    = 25   # sous les combattants (101+), au-dessus du fond
      # ── Distorsion permanente ───────────────────────────────────────────────
      # Amplitude volontairement faible : c'est un frémissement, pas une vague. 0.006 de la texture
      # vaut ~1,9 px à l'écran, ce qui suffit largement sur des lignes de 1 px.
      DISTORTION_AMPLITUDE = 0.006
      DISTORTION_SCALE     = 3.2  # échelle du motif ; plus haut = ondulations plus serrées
      # ⚠️ C'EST LE RÉGLAGE DE DISCRÉTION : ça doit légèrement se voir quand on
      # fixe du regard, pas devenir le centre de l'attention. L'œil détecte d'abord le MOUVEMENT
      # RAPIDE, surtout en vision périphérique et surtout sur un effet qui couvre tout le viewport :
      # ralentir suffit donc à faire passer le frémissement à l'arrière-plan, sans toucher à son
      # amplitude. Les sinusoïdes tournaient à ~1 cycle/s, elles sont désormais à ~0,3 — une
      # oscillation complète prend 3 à 4 s.
      DISTORTION_SPEED     = 0.3
      # ────────────────────────────────────────────────────────────────────────

      # @param viewport [Viewport]
      # @param scene [Battle::Scene]
      def initialize(viewport, scene)
        @viewport = viewport
        @scene = scene
        @fade = 0
        @state = :in
        @frame = 0
      end

      # Crée le sprite, centré sur l'écran et prêt à se refermer
      # @return [void]
      def start
        # ShaderedSprite et non Sprite : c'est ce qui permet de lui poser un shader.
        @sprite = ShaderedSprite.new(@viewport)
        @sprite.bitmap = RPG::Cache.animation(BITMAP_PATH)
        @sprite.set_origin(@sprite.bitmap.width / 2, @sprite.bitmap.height / 2)
        @sprite.set_position(@viewport.rect.width / 2, @viewport.rect.height / 2)
        @sprite.z = SPRITE_Z
        @sprite.opacity = 0
        @sprite.zoom = ZOOM_IN
        # ⚠️ INDISPENSABLE pour que le décor passe SOUS les combattants. Poser un `z` ne suffit
        # pas : le viewport ne réordonne ses sprites qu'à la demande, donc un sprite créé après
        # les battlers s'affiche par-dessus eux malgré un `z` inférieur. Tout ce qui insère un
        # sprite dans le viewport de combat appelle `sort_z` — `ParticleTerrainAnimation` de ce
        # dossier comme `SunnyAnimation` de PSDK.
        @viewport.sort_z
        setup_distortion
      end

      # Fait avancer la distorsion, puis gère l'arrivée ou la disparition.
      # @return [void]
      def update
        return if @sprite.nil? || @sprite.disposed?

        update_distortion
        if @state == :in
          @fade += 1 if @fade < FADE_IN
          ratio = @fade / FADE_IN.to_f
          @sprite.opacity = (OPACITY * ratio).to_i
          # La pièce se referme : le zoom rejoint 1 en même temps que l'opacité.
          @sprite.zoom = ZOOM_IN + (1.0 - ZOOM_IN) * ratio
        else
          @fade -= 1 if @fade.positive?
          @sprite.opacity = (OPACITY * @fade / FADE_OUT.to_f).to_i
        end
      end

      # Demande la disparition de l'effet
      # @return [void]
      def fade_out
        @state = :out
        @fade = FADE_OUT
      end

      # @return [Boolean] l'effet est-il en train de disparaître ?
      def fading_out?
        return @state == :out
      end

      # @return [Boolean] le fondu de sortie est-il terminé ?
      def finished?
        return @state == :out && @fade <= 0
      end

      # Libère le sprite
      # @return [void]
      def dispose_sprites
        @sprite.dispose if @sprite && !@sprite.disposed?
        @sprite = nil
        @shader = nil
      end

      private

      # Pose le shader de distorsion. Ses réglages ne changent plus ensuite : seul le temps avance.
      # @return [void]
      def setup_distortion
        @shader = Shader.create(:trick_room_distortion)
        @shader.set_float_uniform('distortion_amplitude', DISTORTION_AMPLITUDE)
        @shader.set_float_uniform('distortion_scale', DISTORTION_SCALE)
        @shader.set_float_uniform('distortion_speed', DISTORTION_SPEED)
        # Rapport d'aspect de la texture, sans quoi le motif serait étiré horizontalement.
        @shader.set_float_uniform('distortion_ratio', @sprite.bitmap.width.to_f / @sprite.bitmap.height)
        @shader.set_float_uniform('distortion_time', 0)
        @sprite.shader = @shader
      end

      # Avance le temps du shader. Le modulo n'est qu'une sécurité : sur un effet qui durerait très
      # longtemps, l'argument des sinusoïdes finirait par dépasser la précision d'un flottant
      # 32 bits et le frémissement deviendrait saccadé. Trick Room ne tenant que 5 tours, le seuil
      # (une heure) n'est jamais atteint en pratique.
      # @return [void]
      def update_distortion
        return unless @shader

        @frame = (@frame + 1) % 216_000
        @shader.set_float_uniform('distortion_time', @frame / 60.0)
      end
    end

    register(:trick_room, TrickRoomAnimation)
  end
end
