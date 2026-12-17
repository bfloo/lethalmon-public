ya = Yuki::Animation
# Fling — the held item arcs over the field, leaving a dark smoke trail behind it.
#
# The trail is not a single burst: each puff spawns along the item's path and fades in place
# while the item keeps moving, rather than all being launched from one point.
#
# fling.ogg peaks at 0.70s, which is the impact, not the throw. The item is launched at 0.12s
# and takes 0.58s to arrive, landing right on the peak.
throw_at = 0.12
travel = 0.58
impact_at = throw_at + travel   # 0,70 s — le pic du son
trail_count = 9
particle_z = 600
body_y = -30
smoke_tone = [0.3, 0.27, 0.32]

# --- 1: the item arcing through the air ---
create_item = ya.create_sprite(:viewport, 'fl_item', Sprite, nil,
                               [:load, 'circle_particle', :animation],
                               [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 8, 8])

item_animation = ya.player(
  ya.wait(throw_at),
  ya.particle_on_sprite_command('fl_item', :user, 0, body_y),
  ya.particle_zoom(0.06, 'fl_item', :user, 0, 1.5),
  ya.parallel(
    # In ya.parallel, the first argument plays last: the neutral wait must outlast the movement,
    # which itself must run before the scalar_offset that curves it, or the arc flattens out.
    # scalar_offset is cumulative, which is wrong for a round trip but correct here.
    ya.wait(travel),
    ya.particle_move_to_sprite_offset(travel, 'fl_item', :user, :target, 0, body_y),
    ya.scalar_offset(travel, 'fl_item', :y, :y=, body_y, -72,
                     distortion: :SQUARE010_DISTORTION),
    ya.rotation(travel, 'fl_item', 0, 540)   # rotation() takes degrees: a full turn and a half
  ),
  ya.dispose_sprite('fl_item')
)

# --- 2: the smoke trail, seeded along the path ---
# Each puff follows the same arc as the item but stops partway through, marking where the item
# was and fading there, which produces a trail without needing to know the field's geometry.
trail = trail_count.times.map { |i| "fl_smoke_#{i}".freeze }
create_trail = trail.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 8, 8])
end

trail_animations = trail.map.with_index do |s, i|
  reached = (i + 1).to_f / (trail_count + 1)   # fraction of the path where this puff stops
  leg = travel * reached
  next ya.player(
    ya.tone_animation(0, s, smoke_tone + [1]),
    ya.wait(throw_at),
    ya.particle_on_sprite_command(s, :user, 0, body_y),
    ya.send_command_to(s, :opacity=, 150),
    ya.send_command_to(s, :zoom=, 1.1),
    ya.parallel(
      ya.wait(leg),
      ya.particle_move_to_sprite_offset(leg, s, :user, :target, 0, body_y),
      ya.scalar_offset(leg, s, :y, :y=, body_y, -72 * reached,
                       distortion: :SQUARE010_DISTORTION)
    ),
    # It expands and fades in place: dissipating smoke, not a moving particle.
    ya.parallel(
      ya.scalar(0.45, s, :zoom=, 1.1, 2.1),
      ya.opacity_change(0.45, s, 150, 0)
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(create_item, *create_trail),
  ya.resolved(
    ya.parallel(
      item_animation,
      *trail_animations,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.26, -14, 6)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.4, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 14, duration: 0.4, radius: 54,
                      tone: [0.85, 0.8, 0.75])
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/fling'),
    ya.parallel(
      ya.player(ya.wait(0.04), ya.user_lunge(0.2, 14, -9)),
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(4, 0.07, 3))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:fling, :first_use, animation_user, animation_target)
