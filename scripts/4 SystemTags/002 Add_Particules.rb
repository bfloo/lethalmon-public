class Game_Character

  attr_accessor :particles_disabled

  # Show an emotion to an event or the player
  # @param type [Symbol] the type of emotion (see wiki)
  # @param wait [Integer] the number of frame the event will wait after this command.
  # @param params [Hash] particle params
  def emotion(type, wait = 34, params = {})
    Yuki::Particles.add_particle(self, type, params)
    @wait_count = wait
    @move_type_custom_special_result = true if wait > 0
  end

  Game_Character::PARTICLES_METHODS[TSea] = :particle_push_sea
  # C'est pour faire des bulles sous l'eau
  Game_Character::PARTICLES_METHODS[TUnderWater] = :particle_push_bubblewalk
  # C'est pour Cascade
  Game_Character::PARTICLES_METHODS[WaterFall] = :particle_push_waterfall
  # C'est pour plusieurs types de particules différents
  Game_Character::PARTICLES_METHODS[TempTag] = :particle_push_temptag
  # C'est pour le DJ11
  Game_Character::PARTICLES_METHODS[DarkGrass] = :particle_push_custom_darkgrass
  # C'est pour le DJ16
  Game_Character::PARTICLES_METHODS[FlowerGrass] = :particle_push_custom_flowergrass
  # C'est pour le DJ23
  Game_Character::PARTICLES_METHODS[WaterGrass] = :particle_push_custom_watergrass
  # C'est pour le DJ12
  Game_Character::PARTICLES_METHODS[OrangeGrass] = :particle_push_custom_orange_grass
  # C'est la trace laissée derrière soi sur la pente du DJ26
  Game_Character::PARTICLES_METHODS[DJ26_Slide] = :particle_push_dj26_slide

  # Particule des bulles
  def particle_push_sea
    Yuki::Particles.add_particle(self, :sea)
  end

  # Particule des bulles
  def particle_push_bubblewalk
    Yuki::Particles.add_particle(self, :bubblewalk)
  end
  # Particule pour Cascade
  def particle_push_waterfall
    Yuki::Particles.add_particle(self, :waterfall)
  end
  # Particule pour TempTag
  def particle_push_temptag
    Yuki::Particles.add_particle(self, :temptag)
  end
  # Particule pour DarkGrass
  def particle_push_custom_darkgrass
    Yuki::Particles.add_particle(self, :custom_darkgrass)
  end
  # Particule pour FlowerGrass
  def particle_push_custom_flowergrass
    Yuki::Particles.add_particle(self, :custom_flowergrass)
  end
  # Particule pour WaterGrass
  def particle_push_custom_watergrass
    Yuki::Particles.add_particle(self, :custom_watergrass)
  end
  # Particule pour OrangeGrass
  def particle_push_custom_orange_grass
    Yuki::Particles.add_particle(self, :custom_orange_grass)
  end
  # Trace de glissade du DJ26
  def particle_push_dj26_slide
    Yuki::Particles.add_particle(self, :dj26_slide)
  end
end

module Yuki
  module Particles
    module_function

    # Décale toutes les particules vivantes, pour qu'elles suivent un personnage téléporté.
    #
    # Une téléportation sur la même map ne détruit pas la pile de particules (un warp sans
    # transition ne dispose pas le spriteset, et le viewport comme les map_datas sont réutilisés) :
    # les particules restent simplement à leur ancienne position. Les décaler du même delta que le
    # personnage fait voyager sa traînée avec lui, en conservant l'état et l'avancement du fondu
    # de chaque marque.
    #
    # Les parallaxes et les bâtiments de la pile sont du décor calé sur la map : on ne touche
    # qu'aux particules.
    #
    # @param delta_x [Integer]
    # @param delta_y [Integer]
    # @return [void]
    def shift_all(delta_x, delta_y)
      return if delta_x == 0 && delta_y == 0
      return unless ready?

      @stack.each do |object|
        next unless object.is_a?(Particle_Object)
        next if object.disposed

        object.shift(delta_x, delta_y)
      end
    end
  end

  class Particle_Object
    # Déplace la particule sans toucher à son état ni à son compteur d'animation.
    #
    # @param delta_x [Integer]
    # @param delta_y [Integer]
    # @return [void]
    def shift(delta_x, delta_y)
      @x += delta_x
      @y += delta_y
    end
  end
end