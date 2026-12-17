# Bursts particles outward from a battler on impact.
#
# Adapted from the official Karate Chop animation: about twenty small particles fly from the
# center of the body in every direction, shrinking as they go.
#
# The scatter comes from RadiusMoveAnimation (200 RadialAnimation.rb): each particle draws a
# RANDOM ANGLE in its own start(), which is enough to spread them even though they all receive
# identical parameters. It also orients the sprite along its direction of travel, and starts from
# the CENTER of the reference sprite (y - bitmap.height / 2), not its feet, so the burst erupts
# from the body, which is what an impact wants.
#
# The resolved call stays at the head of the sequence, and any delay is carried by each particle
# (wait(delay)) rather than a wait placed before the call: a late-triggered ya.resolved doubles its
# own start delay. In other words, ya.player(ya.wait(0.3), ya.impact_burst(...)) would be a bug;
# pass delay: 0.3 instead.

module Yuki
  module Animation
    module_function

    # Creates a burst of particles scattered around a battler.
    # @param on [Symbol] :target (impact received) or :user (the user itself explodes)
    # @param delay [Float] delay before the burst, to sync it with the impact
    # @param count [Integer] number of particles
    # @param duration [Float] duration of the burst
    # @param radius [Integer] distance traveled in pixels
    # @param tone [Array<Float>, nil] RGB tint of the particles; the 4th channel is always 1, which
    #   REPLACES the original color (the engine's color_process does mix(frag, color, color.a)).
    #   Pass nil for a particle that already carries its own gradient, since tinting it would
    #   flatten it to a single flat color.
    # @param sprite [String] particle to project. circle_particle (16x16) is the engine's neutral
    #   particle, meant to be tinted; a custom-drawn particle should be paired with tone: nil.
    # @param origin [Integer] half-size of the particle, to center it (8 for 16x16, 16 for 32x32)
    # @param z [Integer, nil] depth. Defaults to none, so the burst passes BEHIND the battlers;
    #   set it to pass in front of them while staying under another sprite of the animation.
    # @param prefix [String] prefix for the sprite names in the resolver. Change it only when the
    #   same animation calls this helper more than once, since the names would otherwise collide
    #   between calls and the bursts would step on each other.
    # @return [Player]
    def impact_burst(on, delay: 0, count: 18, duration: 0.45, radius: 55, tone: [1, 0.9, 0.5],
                     sprite: 'circle_particle', origin: 8, z: nil, prefix: 'burst')
      particles = count.times.map { |i| :"#{prefix}_#{i}" }

      creations = particles.map do |name|
        properties = [[:opacity=, 0], [:set_origin, origin, origin]]
        properties << [:z=, z] if z
        create_sprite(:viewport, name, Sprite, nil, [:load, sprite, :animation], *properties)
      end

      jets = particles.map do |name|
        effects = [radius_move(duration, name, on, radius), scalar(duration, name, :zoom=, 1, 0)]
        effects << tone_animation(duration, name, tone + [1]) if tone

        player(
          wait(delay),
          send_command_to(name, :opacity=, 255),
          parallel(*effects)
        )
      end

      return player(
        parallel(*creations),
        resolved(parallel(*jets)),
        parallel(*particles.map { |name| dispose_sprite(name) })
      )
    end

    # Ring of particles spreading REGULARLY from a point, unlike +impact_burst+ which scatters
    # them randomly.
    #
    # radius_move, which impact_burst relies on, draws its angle with rand in start() and doesn't
    # expose it, so a regular circle isn't reachable that way. This uses move_particle_on_sprite
    # instead, which moves a particle between two COMPUTED offsets around the battler, each
    # particle getting the angle i * 360 / count.
    #
    # @param on [Symbol] :target or :user, the battler used as reference point
    # @param delay [Float] delay before the ring (same resolved/delay: caveat as impact_burst:
    #   never a wait placed before the call)
    # @param count [Integer] number of particles spread around the circle
    # @param duration [Float] duration of the spread
    # @param radius [Integer] radius reached, in pixels
    # @param offset_y [Integer] height of the circle's center relative to the battler's FEET
    #   (negative to aim at its body), aligned on the sprite the ring opens around
    # @param zoom [Float] starting size of the particles, which then shrinks to 0
    # @param sprite [String] particle to project
    # @param origin [Integer] half-size of the particle (8 for 16x16, 16 for 32x32)
    # @param tone [Array<Float>, nil] RGB tint, or nil for a particle that already has its own colors
    # @param z [Integer, nil] depth; without it the ring passes behind the battlers
    # @param prefix [String] REQUIRED if the same animation opens more than one ring (e.g. Parabolic
    #   Charge, which layers two): without it, sprite names collide in the resolver and the second
    #   ring drives the first ring's sprites.
    # @return [Player]
    def impact_ring(on, delay: 0, count: 10, duration: 0.4, radius: 45, offset_y: 0, zoom: 1.0,
                    sprite: 'circle_particle', origin: 8, tone: nil, z: nil, prefix: 'ring')
      particles = count.times.map { |i| :"#{prefix}_#{i}" }

      creations = particles.map do |name|
        properties = [[:opacity=, 0], [:set_origin, origin, origin]]
        properties << [:z=, z] if z
        create_sprite(:viewport, name, Sprite, nil, [:load, sprite, :animation], *properties)
      end

      jets = particles.map.with_index do |name, i|
        angle = i * 2 * Math::PI / count
        final_x = (radius * Math.cos(angle)).round
        final_y = offset_y + (radius * Math.sin(angle)).round
        effects = [move_particle_on_sprite(duration, name, on, 0, offset_y, final_x, final_y),
                   scalar(duration, name, :zoom=, zoom, 0)]
        effects << tone_animation(duration, name, tone + [1]) if tone

        player(
          wait(delay),
          send_command_to(name, :opacity=, 255),
          parallel(*effects)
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
