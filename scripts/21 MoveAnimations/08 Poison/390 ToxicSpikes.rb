ya = Yuki::Animation
# Toxic Spikes — the user scatters toxic spikes on the target's side of the field.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.085], [1, 0.085], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.085], [6, 0.085], [7, 0.085],
               [8, 0.085], [9, 0.085], [10, 0.085], [11, 0.085], [12, 0.085], [13, 0.085], [14, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/toxic_spikes', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/toxic_spikes'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:toxic_spikes, :first_use, animation_user, animation_target)
