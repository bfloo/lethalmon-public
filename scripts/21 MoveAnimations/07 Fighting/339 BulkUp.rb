ya = Yuki::Animation
# Bulk Up — the user flexes. Wide sheet (192px frames), anchor y=130 as required by this sheet.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.085], [1, 0.075], [2, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 192, 0, 192, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/bulk_up', :animation], [:set_rect, 0, 0, 192, 192], [:zoom=, 0], [:set_origin, 96, 130]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/bulk_up'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:bulk_up, :first_use, animation_user, animation_target)
