ya = Yuki::Animation
# Meteor Mash — a steel-hard punch bursts into stars, with the user lunging forward.
animation_user = ya.player(ya.wait(0.4), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [3, 0.15], [4, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/meteor_mash', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/meteor_mash'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# The fist winds up before bursting into stars on frame 2, at 0.40s.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.45, tone: [0.75, 0.85, 1]))

Battle::MoveAnimation.register_specific_animation(:meteor_mash, :first_use, animation_user, animation_target)
