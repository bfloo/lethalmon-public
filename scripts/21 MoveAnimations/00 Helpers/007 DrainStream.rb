# Energy stream flowing from the target back to the user, for drain moves.
#
# Adapted from the official Leech Seed animation, the only official animation using
# particle_move_to_sprite (the function that moves a particle from one battler to another).
#
# Particles converge on the user's sprite RESOLVED AT RUNTIME, so the stream lands correctly
# regardless of battler positions or side, rather than baking a fixed heal path into a sprite
# sheet that draws both the outgoing and returning energy.
#
# particle_move_to_sprite draws a random offset in its own start() (like radius_move), which is
# what spreads the stream out even with identical parameters, and it starts from the CENTER of the
# source sprite (y - bitmap.height / 2), not its feet. PSDK computes the arrival height using the
# SOURCE sprite's bitmap, not the destination's (060 MoveParticleAnimation.rb): if the target is
# much taller than the user, particles land slightly high. That's in pokemonsdk and out of scope
# here.
#
# The sprite is created at zoom: 0 and only grown after being positioned
# (particle_random_sprite_command), so it never flashes for one frame at (0, 0).
#
# As with impact_burst, this helper contains a ya.resolved: set the delay via delay:, never via a
# ya.wait placed before the call, since a late-triggered resolved doubles its own start delay.

module Yuki
  module Animation
    module_function

    # Creates a stream of particles flowing from the target to the user.
    # @param delay [Float] delay before the first particle (the drain begins after the pull)
    # @param count [Integer] number of particles
    # @param duration [Float] travel time of a single particle
    # @param step [Float] offset between two particles; this is what reads as a continuous STREAM
    #   rather than a simultaneous burst
    # @param spread [Float] dispersion, as a fraction of the sprites' size (0 = dead center)
    # @param tone [Array<Float>] RGB tint of the particles
    # @param zoom [Float] starting size; the particle shrinks to 0 as it gets absorbed
    # @return [Player]
    def drain_stream(delay: 0, count: 12, duration: 0.5, step: 0.05, spread: 0.55,
                     tone: [0.4, 1, 0.45], zoom: 0.8)
      particles = count.times.map { |i| :"drain_#{i}" }

      creations = particles.map do |name|
        create_sprite(:viewport, name, Sprite, nil, [:load, 'circle_particle', :animation],
                      [:opacity=, 255], [:zoom=, 0], [:set_origin, 8, 8])
      end

      jets = particles.map.with_index do |name, i|
        player(
          wait(delay + i * step),
          particle_random_sprite_command(name, :target, spread, spread),
          parallel(
            particle_move_to_sprite(duration, name, :target, :user, spread, spread),
            tone_animation(duration, name, tone + [1]),
            scalar(duration, name, :zoom=, zoom, 0)
          )
        )
      end

      return player(
        parallel(*creations),
        resolved(parallel(*jets)),
        parallel(*particles.map { |name| dispose_sprite(name) })
      )
    end
  end
end
